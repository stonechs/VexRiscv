"""Check the generated shared multiplier and shifter against independent expressions."""
from pathlib import Path
import re
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'script'))
from release_v4820.test import run, suite, ide, env, root

def check(build):
    work = build / 'sim/mulshift_unit'
    work.mkdir(parents=True, exist_ok=True)
    rtl = (build / 'MuraxJtag.v').read_text()
    match = re.search(r'(?ms)^module ExMulShift\s*\(.*?^endmodule\b', rtl)
    if not match:
        raise RuntimeError('ExMulShift module missing')
    (work / 'ExMulShift.v').write_text(match[0] + '\n')
    run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'tb', '-o', 'unit.vvp',
         'ExMulShift.v', ide / 'simlib/gw1n/prim_sim.v',
         root / 'tests/mulshift/exmulshift_tb.v'], work, 'compile.log', env)
    run([suite / 'bin/vvp.exe', 'unit.vvp'], work, 'run.log', env)
    if 'PASS isolated ExMulShift checks=28352' not in (work / 'run.log').read_text():
        raise RuntimeError('ExMulShift unit test failed')

if __name__ == '__main__':
    check(Path(sys.argv[1]).resolve())
