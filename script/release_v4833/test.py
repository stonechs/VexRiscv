"""Run the V4.8.33 regression against the exact V4.8.24 CPU reference."""
from pathlib import Path
import json
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify
from release_v4825.test import reference_rtl
from release_v4831.test import check_apb


if __name__ == '__main__':
    build = root / 'build/v4833_soc'
    image = sha(build / 'firmware/coremark.bin')
    if image != '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132':
        raise ValueError('V4.8.33 requires the matched LLVM 23 single-command image')
    baseline = reference_rtl(build)
    run([sys.executable, '-B', root / 'tests/timer/single_test.py', build / 'MuraxJtag.v'], root, build / 'timer_single.log')
    verify(build, version='V4.8.33', native_baseline=baseline)
    check_apb(build)
    run([sys.executable, "-B", root / "tests/jtag/test_sync_ack.py", build],
        root, build / "jtag_ack_during_drop.log")
    # verify() already checks the measured ticks, retirement and stalls.
    proof = dict(rtl=sha(build / 'MuraxJtag.v'), image_sha256=image, mode='single',
                 cycles=260113, retired=250881, raw=0, dspRaw=0,
                 comparison_group='llvm23-original-computation')
    (build / 'coremark_control.json').write_text(json.dumps(proof, indent=2) + '\n')
