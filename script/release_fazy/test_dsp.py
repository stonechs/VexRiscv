"""Run the registered DSP test against V5.0.7 generated RTL."""
import argparse
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, suite

parser = argparse.ArgumentParser()
parser.add_argument('--rtl', type=Path, default=root / 'build/v507_soc/MuraxJtag.v')
args = parser.parse_args()
out = root / 'build/fazy_dsp_test'
out.mkdir(parents=True, exist_ok=True)
rtl = args.rtl.resolve()
for top, source in [
    ('dsp_tb', 'area_datapath/dsp_registered_tb.v'),
    ('dsp_lane_tb', 'area_datapath/dsp_lane_tb.v'),
    ('branch_alu_tb', 'area_fetch/branch_alu_tb.v'),
    ('upper_src_tb', 'area_datapath/upper_src_tb.v'),
]:
    image = out / (top + '.vvp')
    subprocess.run([
        str(suite / 'bin/iverilog.exe'), '-g2012', '-DSYNTHESIS', '-DFAZY_DSP_REG', '-s', top,
        '-o', str(image), str(rtl), str(ide / 'simlib/gw1n/prim_sim.v'),
        str(root / 'tests' / source),
    ], cwd=out, env=env, check=True)
    # The CPU reads its register file initialization image relative to cwd.
    subprocess.run([str(suite / 'bin/vvp.exe'), str(image)], cwd=rtl.parent, env=env, check=True)
