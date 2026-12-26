"""Check either DSP writeback configuration using generated RTL."""
import argparse
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, suite

parser = argparse.ArgumentParser()
parser.add_argument('--rtl', type=Path)
parser.add_argument('--version', choices=('5.0.12', '5.0.13', '5.0.14', '5.0.15', '5.0.16', '5.0.17', '5.0.18', '5.0.19', '5.0.20', '5.0.21', '5.0.22'), default='5.0.22')
parser.add_argument('--dsp-output-reg', type=int, choices=(0, 1), default=1)
parser.add_argument('--bounds-check', type=int, choices=(0, 1))
args = parser.parse_args()
bounds = args.bounds_check if args.bounds_check is not None else int(args.version not in ('5.0.20', '5.0.21', '5.0.22'))
if args.version not in ('5.0.20', '5.0.21', '5.0.22') and not bounds:
    parser.error('BoundsCheck is available from V5.0.20')
mode = args.dsp_output_reg
version = args.version.replace('.', '')
parser_default = 0 if args.version in ('5.0.16', '5.0.17', '5.0.18', '5.0.19', '5.0.20', '5.0.21', '5.0.22') else 3
suffix = '' if mode else '_ext'
if parser_default != 3:
    suffix += f'_socdsp{parser_default}'
if bounds and args.version in ('5.0.20', '5.0.21', '5.0.22'):
    suffix += '_bounds'
build = f'v{version}{suffix}_soc'
out = root / 'build' / (build + '_dsp_test')
out.mkdir(parents=True, exist_ok=True)
rtl = (args.rtl or root / 'build' / build / 'MuraxJtag.v').resolve()
defines = ['-DFAZY_RF_PORTS'] + (['-DFAZY_DSP_REG'] if mode else [])
if args.version in ('5.0.21', '5.0.22') and mode:
    defines.append('-DFAZY_STORE_FACTOR')
if not bounds:
    defines.append('-DFAZY_NO_BOUNDS')
if args.version not in ('5.0.17', '5.0.18', '5.0.19', '5.0.20', '5.0.21', '5.0.22'):
    defines.append('-DFAZY_PRE_5017')
cases = [
    ('fetch_offset_tb', 'area_fetch/fetch_offset_tb.v'),
    ('raw_interlock_tb', 'area_datapath/raw_interlock_tb.v'),
    ('ex_writeback_tb', 'area_datapath/ex_writeback_tb.v'),
    ('dsp_lane_tb', 'area_datapath/dsp_lane_tb.v'),
    ('branch_alu_tb', 'area_fetch/branch_alu_tb.v'),
    ('upper_src_tb', 'area_datapath/upper_src_tb.v'),
]
if args.version in ('5.0.14', '5.0.15', '5.0.16', '5.0.17', '5.0.18', '5.0.19', '5.0.20', '5.0.21', '5.0.22'):
    cases.extend([('loader_bus_tb', 'fazy/loader_bus_tb.v'),
                  ('timer_bus_tb', 'fazy/timer_bus_tb.v')])
if args.version in ('5.0.21', '5.0.22'):
    cases.append(('store_regression', 'fazy/v5021_store_tb.v'))
if args.version == '5.0.22':
    cases.append(('write_valid_tb', 'fazy/v5022_write_valid_tb.v'))
if mode:
    cases.append(('dsp_tb', 'area_datapath/dsp_registered_tb.v'))
for top, source in cases:
    image = out / (top + '.vvp')
    subprocess.run([
        str(suite / 'bin/iverilog.exe'), '-g2012', '-DSYNTHESIS', *defines, '-s', top,
        '-o', str(image), str(rtl), str(ide / 'simlib/gw1n/prim_sim.v'),
        str(root / 'tests' / source),
    ], cwd=out, env=env, check=True)
    # The CPU reads its register file initialization image relative to cwd.
    subprocess.run([str(suite / 'bin/vvp.exe'), str(image)], cwd=rtl.parent, env=env, check=True)
