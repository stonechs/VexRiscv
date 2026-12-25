"""Run the V4.8.29 regression against the exact V4.8.24 CPU reference."""
from pathlib import Path
import shutil
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, verify, gcc, env
from release_v4825.test import reference_rtl


def check_apb(build):
    """Exercise the SoC read mux in the same simulator used for the benchmarks."""
    bench = build / 'sim'
    test = bench / 'apb_reads'
    test.mkdir(exist_ok=True)
    run([gcc / 'riscv-none-elf-gcc.exe', '-march=rv32im', '-mabi=ilp32', '-mno-relax',
         '-nostdlib', '-Wl,--no-relax', '-T', bench / 'split.ld',
         root / 'tests/timer/apb_reads.S', '-o', 'read.elf'], test, 'build.log')
    run([gcc / 'riscv-none-elf-objcopy.exe', '-O', 'binary', 'read.elf', 'read.bin'], test, 'copy.log')
    run([sys.executable, '-B', bench / 'prepare.py', 'read.bin', '.'], test, 'prep.log')
    for image in build.glob('MuraxJtag.v_*.bin'):
        shutil.copy2(image, test)
    run([bench / 'obj/Vbenchmark_ram_tb.exe', '+DIRECTED'], test, 'sim.log', env)
    log = (test / 'sim.log').read_text()
    if 'PASS benchmark cycles=1' not in log or 'APB checked reads=8' not in log:
        raise RuntimeError('APB read mux regression failed')
    print('PASS timer, GPIO and unmapped APB reads')


if __name__ == '__main__':
    build = root / 'build/v4829_soc'
    baseline = reference_rtl(build)
    run([sys.executable, '-B', root / 'tests/timer/compare.py', baseline, build / 'MuraxJtag.v',
         '--output', build / 'sim/timer_compare'], root, build / 'timer_compare.log')
    verify(build, version='V4.8.29', native_baseline=baseline)
    check_apb(build)
