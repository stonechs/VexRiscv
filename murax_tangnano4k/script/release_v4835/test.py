"""Run the V4.8.35 regression against the exact V4.8.24 CPU reference."""
from pathlib import Path
import json
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify, suite, env
from release_v4825.test import reference_rtl
from release_v4831.test import check_apb
from mulshift_unit import check as check_mulshift


if __name__ == '__main__':
    build = root / 'build/v4835_soc'
    image = sha(build / 'firmware/coremark.bin')
    if image != '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132':
        raise ValueError('V4.8.35 requires the matched LLVM 23 single-command image')
    run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'single_sample_tb',
         '-o', 'single_sample.vvp', 'rtl/jtag_user1_word_loader_ram.v',
         'rtl/jtag_user1_word_loader_sync_ip.v', root / 'tests/jtag/single_sample_tb.v'],
        build, 'single_sample_compile.log', env)
    run([suite / 'bin/vvp.exe', 'single_sample.vvp'], build, 'single_sample.log', env)
    if 'PASS single-sample input and edge checks: 15' not in (build / 'single_sample.log').read_text():
        raise RuntimeError('Single-sample JTAG test failed')
    check_mulshift(build)
    baseline = reference_rtl(build)
    run([sys.executable, '-B', root / 'tests/timer/single_test.py', build / 'MuraxJtag.v'], root, build / 'timer_single.log')
    verify(build, version='V4.8.35', native_baseline=baseline)
    check_apb(build)
    run([sys.executable, "-B", root / "tests/jtag/test_sync_ack.py", build],
        root, build / "jtag_ack_during_drop.log")
    # verify() already checks the measured ticks, retirement and stalls.
    proof = dict(rtl=sha(build / 'MuraxJtag.v'), image_sha256=image, mode='single',
                 cycles=260113, retired=250881, raw=0, dspRaw=0,
                 comparison_group='llvm23-original-computation')
    (build / 'coremark_control.json').write_text(json.dumps(proof, indent=2) + '\n')
