"""Run the registered DSP test against V5.0.6 generated RTL."""
import argparse
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, suite

parser = argparse.ArgumentParser()
parser.add_argument('--rtl', type=Path, default=root / 'build/v506_soc/MuraxJtag.v')
args = parser.parse_args()
out = root / 'build/fazy_dsp_test'
out.mkdir(parents=True, exist_ok=True)
subprocess.run([
    str(suite / 'bin/iverilog.exe'), '-g2012', '-s', 'dsp_tb',
    '-o', str(out / 'dsp.vvp'), str(args.rtl.resolve()),
    str(ide / 'simlib/gw1n/prim_sim.v'),
    str(root / 'tests/area_datapath/dsp_registered_tb.v'),
], cwd=out, env=env, check=True)
subprocess.run([str(suite / 'bin/vvp.exe'), 'dsp.vvp'], cwd=out, env=env, check=True)
