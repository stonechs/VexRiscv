"""Generate and test fixed-target routing and optional overflow diagnostics."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'script'))
from release_v4820.test import env, suite, ide


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT.parent / 'experiments/v4851_options')
    parser.add_argument('--reuse-generated', action='store_true',
                        help='Test existing generated variants in the output directory')
    args = parser.parse_args()
    base = args.output.resolve()
    if not args.reuse_generated:
        if base.exists():
            raise FileExistsError(f'{base} exists. Choose another output or use --reuse-generated')
        base.mkdir(parents=True)
        shell = shutil.which('pwsh') or shutil.which('powershell')
        if not shell:
            raise RuntimeError('PowerShell is required')
        for target in ('ram', 'gpio', 'timer'):
            work = base / target
            with (base / (target + '_generate.log')).open('w', encoding='utf8') as log:
                subprocess.run([shell, '-NoProfile', '-File',
                    str(ROOT / 'script/release_v4851/generate.ps1'),
                    '-OutputDirectory', str(work), '-DisableDataAddressDecode',
                    '-FixedDataTarget', target.upper(), '-CheckArithmeticOverflow'],
                    cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
    records = []
    for target in ('ram', 'gpio', 'timer'):
        work = base / target
        rtl = work / 'MuraxJtag.v'
        digest = hashlib.sha256(rtl.read_bytes()).hexdigest()
        if 'io_arithmeticOverflow' not in rtl.read_text(encoding='utf8'):
            raise ValueError(f'Missing diagnostic port in {rtl}')
        for test, marker in [('route', 'fixed route transactions'), ('overflow', 'overflow checks')]:
            start = time.monotonic()
            commands = [
                [suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-DAREA_DSP_REG',
                 '-DTARGET_' + target.upper(), '-s', test + '_tb', '-o', test + '.vvp',
                 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v', ROOT / ('tests/v4851/' + test + '_tb.v')],
                [suite / 'bin/vvp.exe', test + '.vvp']]
            for phase, command in zip(('compile', 'run'), commands):
                with (work / (test + '_' + phase + '.log')).open('w', encoding='utf8') as log:
                    subprocess.run(list(map(str, command)), cwd=work, env=env, stdout=log,
                                   stderr=subprocess.STDOUT, check=True, timeout=120)
            text = (work / (test + '_run.log')).read_text(encoding='utf8', errors='replace')
            match = re.search(r'PASS ' + marker + r'=(\d+)', text)
            if not match:
                raise RuntimeError(text)
            records.append(dict(target=target, test=test, status='PASS', checks=int(match[1]),
                                seconds=round(time.monotonic()-start, 3), rtl_sha256=digest))
            print(records[-1], flush=True)
    (base / 'directed_summary.json').write_text(json.dumps(records, indent=2)+'\n', encoding='utf8')


if __name__ == '__main__':
    main()
