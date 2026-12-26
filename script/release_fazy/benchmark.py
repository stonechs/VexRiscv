"""Build and run the fazy RTL benchmarks using the board loader interface."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, msys, suite

parser = argparse.ArgumentParser()
parser.add_argument('build', type=Path, help='Gowin build directory containing MuraxJtag.v')
args = parser.parse_args()
design = args.build.resolve(strict=True)
work = design / 'bench'
work.mkdir(exist_ok=True)
top = 'benchmark_ram_tb'


def run(log, command, cwd=work):
    with (work / log).open('w') as stream:
        subprocess.run(command, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT,
                       check=True, timeout=900)
    return (work / log).read_text(errors='replace')


run('verilate.log', [suite / 'bin/verilator_bin.exe', '-DSYNTHESIS', '--cc', '--timing',
                     '--main', '--exe', '--Mdir', 'obj', '--top-module', top, '-Wno-fatal',
                     (design / 'MuraxJtag.v').as_posix(),
                     (ide / 'simlib/gw1n/prim_sim.v').as_posix(),
                     (root / 'tests/fazy/benchmark_ram_tb.v').as_posix()])
run('compile.log', [msys / 'usr/bin/make.exe', '-C', 'obj', '-f', f'V{top}.mk',
                    '-j2', 'USER_CPPFLAGS=-std=gnu++17'])
results = {}
for name in ('coremark', 'dhrystone_100'):
    dest = work / name
    run(name + '_prepare.log', [sys.executable, '-B', root / 'script/harvard/prepare_split4k.py',
                                design / 'firmware' / (name + '.bin'), dest])
    for image in design.glob('MuraxJtag.v*.bin'):
        shutil.copy2(image, dest)
    output = run(name + '.log', [work / 'obj' / f'V{top}.exe'], dest)
    profile = re.search(r'PROFILE ticks=(\d+) retired=(\d+) raw=(\d+) dspRaw=(\d+)', output)
    done = re.search(r'PASS benchmark cycles=(\d+)', output)
    if not profile or not done or done[1] != profile[1]:
        raise RuntimeError(f'Check {work / (name + ".log")} for missing or inconsistent results')
    cycles, retired, raw, dsp_raw = map(int, profile.groups())
    results[name] = dict(cycles=cycles, retired=retired, raw_stalls=raw, dsp_raw_stalls=dsp_raw,
                         per_mhz=(1e6 if name == 'coremark' else 100e6 / 1757) / cycles)
report = json.dumps(results, indent=2)
(work / 'results.json').write_text(report + '\n')
print(report)
