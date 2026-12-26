"""Run V4.8.51 regression and record matched benchmark evidence."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / 'build/v4851_soc'

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

if __name__ == '__main__':
    subprocess.run([sys.executable, '-B', str(ROOT / 'tests/v4851/regression.py'), str(BUILD),
                    *sys.argv[1:]], cwd=ROOT, check=True)
    tests = json.loads((BUILD / 'tests.json').read_text())
    rtl = digest(BUILD / 'MuraxJtag.v')
    image = digest(BUILD / 'firmware/coremark.bin')
    if tests['rtl'] != rtl or image != '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132':
        raise ValueError('RTL or benchmark image mismatch')
    for name, ticks, retired in [('coremark', 260113, 250881), ('dhrystone_100', 38215, 36213)]:
        log = (BUILD / 'sim' / name / 'sim.log').read_text(errors='replace')
        if not re.search(rf'PROFILE ticks={ticks} retired={retired} raw=0 dspRaw=0', log):
            raise ValueError(f'{name} profile mismatch')
    proof = dict(rtl=rtl, image_sha256=image, mode='single', cycles=260113,
                 retired=250881, raw=0, dspRaw=0, comparison_group='llvm23-original-computation')
    (BUILD / 'coremark_control.json').write_text(json.dumps(proof, indent=2) + '\n')
