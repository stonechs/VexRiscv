"""Check either V5.0.9 writeback configuration using generated RTL."""
import argparse
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, suite

parser = argparse.ArgumentParser()
parser.add_argument('--rtl', type=Path)
parser.add_argument('--dsp-output-reg', type=int, choices=(0, 1), default=1)
parser.add_argument('--rv32e', action='store_true')
args = parser.parse_args()
mode = args.dsp_output_reg
build = 'v509' + ('' if mode else '_ext') + ('_e' if args.rv32e else '') + '_soc'
out = root / 'build' / (build + '_dsp_test')
out.mkdir(parents=True, exist_ok=True)
rtl = (args.rtl or root / 'build' / build / 'MuraxJtag.v').resolve()
defines = ['-DFAZY_DSP_REG'] if mode else []
if args.rv32e:
    defines.append('-DFAZY_RV32E')
cases = [
    ('early_decode_tb', 'area_datapath/early_decode_tb.v'),
    ('ex_writeback_tb', 'area_datapath/ex_writeback_tb.v'),
    ('dsp_lane_tb', 'area_datapath/dsp_lane_tb.v'),
    ('branch_alu_tb', 'area_fetch/branch_alu_tb.v'),
    ('upper_src_tb', 'area_datapath/upper_src_tb.v'),
]
if mode:
    cases.append(('dsp_tb', 'area_datapath/dsp_registered_tb.v'))
for top, source in cases:
    image = out / (top + '.vvp')
    subprocess.run([
        str(suite / 'bin/iverilog.exe'), '-g2012', '-DSYNTHESIS', '-DFAZY_EARLY_DECODE', *defines, '-s', top,
        '-o', str(image), str(rtl), str(ide / 'simlib/gw1n/prim_sim.v'),
        str(root / 'tests' / source),
    ], cwd=out, env=env, check=True)
    # The CPU reads its register file initialization image relative to cwd.
    subprocess.run([str(suite / 'bin/vvp.exe'), str(image)], cwd=rtl.parent, env=env, check=True)
