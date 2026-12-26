"""Build a fresh RTL simulator for a fazy SoC and run its short benchmarks."""
import argparse
from pathlib import Path
import re
import shutil
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'script'))
from release_v4820.test import env, ide, msys, read, run, suite

parser = argparse.ArgumentParser()
parser.add_argument('build', type=Path, help='SoC build directory')
parser.add_argument('--coremark', type=Path, help='optional CoreMark image override')
args = parser.parse_args()
soc = args.build.resolve()
work = soc / 'benchmark'
work.mkdir(exist_ok=True)
rtl = soc / 'MuraxJtag.v'
tb = read('tests/benchmarks/benchmark_ram_tb.v').replace("io_gpioA_read(32'd0)", "io_gpioA_read(1'b0)")
monitor = read('script/release_v4830/monitor.vh')
(work / 'benchmark_ram_tb.v').write_text(tb.replace('  task read_word', monitor + '  task read_word'))
defines = ['-DAREA_DSP_REG'] if 'MULT36X36' in rtl.read_text() else []
# Limit expansion of the FPGA library's nested LUT primitives in C++.
run([suite / 'bin/verilator_bin.exe', '-DSYNTHESIS', *defines, '-fno-gate',
     '--cc', '--timing', '--main', '--exe', '--Mdir', 'obj', '--top-module',
     'benchmark_ram_tb', '-Wno-fatal', rtl.as_posix(),
     (ide / 'simlib/gw1n/prim_sim.v').as_posix(), 'benchmark_ram_tb.v'],
    work, 'verilate.log', env)
run([msys / 'usr/bin/make.exe', '-C', 'obj', '-f', 'Vbenchmark_ram_tb.mk',
     '-j1', 'USER_CPPFLAGS=-std=gnu++17'], work, 'compile.log', env)
for name in ('coremark', 'dhrystone_100'):
    image = soc / 'firmware' / (name + '.bin')
    if name == 'coremark' and args.coremark:
        image = args.coremark.resolve()
    run([sys.executable, '-B', root / 'script/harvard/prepare_split4k.py', image, name],
        work, name + '.prep.log', env)
    case = work / name
    for p in soc.glob('MuraxJtag.v*.bin'):
        shutil.copy2(p, case)
    run([work / 'obj/Vbenchmark_ram_tb.exe'], case, 'sim.log', env)
    log = (case / 'sim.log').read_text()
    profile = re.search(r'PROFILE ticks=(\d+) retired=(\d+)', log)
    result = re.search(r'PASS benchmark cycles=(\d+)', log)
    if not profile or not result or result[1] != profile[1]:
        raise RuntimeError(f'{name}: missing or inconsistent benchmark counters')
    cycles = int(result[1])
    score = 1e6 / cycles if name == 'coremark' else 100e6 / (cycles * 1757)
    print(f'{name} cycles={cycles} retired={profile[2]} score/MHz={score:.4f}', flush=True)
