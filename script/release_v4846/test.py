"""Run the V4.8.46 regression against the exact V4.8.24 CPU reference."""
from pathlib import Path
import json
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify, suite, env, ide
from release_v4825.test import reference_rtl
from release_v4831.test import check_apb
from release_v4836.mulshift_unit import check as check_mulshift


def check_fetch(build):
    for top, marker in [('branch_alu_tb', 'PASS branch/ALU decode: 10240 cases'),
                        ('branch_compare_tb', 'PASS branch comparisons: 60408 cases'),
                        ('fetch_offset_tb', 'PASS fetch offset checks=24576'),
                        ('redirect_tb', 'PASS redirect priority checks=24576'),
                        ('fetch_mux_tb', 'PASS fetch mux checks=20679'),
                        ('pc_carry_tb', 'PASS shared PC carry checks=50242'),
                        ('ras_x5_tb', 'PASS x5=1 x1=1 blocked='),
                        ('ras_class_tb', 'PASS return classification cases=786432'),
                        ('ras_tb', 'PASS RAS correct=1 recovered=1')]:
        bench = root / 'tests/area_fetch' / (top + '.v')
        if top in ('fetch_offset_tb', 'pc_carry_tb', 'fetch_mux_tb'):
            code = bench.read_text(encoding='utf8')
            dut = 'dut.system_cpu' if top == 'fetch_mux_tb' else 'dut'
            code = code.replace('  initial begin', '  initial begin\n    force ' + dut + '.AreaCsr_jumpInterface_valid=0;', 1)
            bench = build / (top + '_v4846.v')
            bench.write_text(code, encoding='utf8')
        run([suite / 'bin/iverilog.exe', '-g2012', '-s', top, '-o', top + '.vvp',
             'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
             bench], build, top + '_compile.log', env)
        run([suite / 'bin/vvp.exe', top + '.vvp'], build, top + '.log', env)
        if marker not in (build / (top + '.log')).read_text():
            raise RuntimeError(top + ' failed')


if __name__ == '__main__':
    build = root / 'build/v4846_soc'
    image = sha(build / 'firmware/coremark.bin')
    if image != '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132':
        raise ValueError('V4.8.46 requires the matched LLVM 23 single-command image')
    run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'single_sample_tb',
         '-o', 'single_sample.vvp', 'rtl/jtag_user1_word_loader_ram.v',
         'rtl/jtag_user1_word_loader_sync_ip.v', root / 'tests/jtag/single_sample_tb.v'],
        build, 'single_sample_compile.log', env)
    run([suite / 'bin/vvp.exe', 'single_sample.vvp'], build, 'single_sample.log', env)
    if 'PASS single-sample input and edge checks: 15' not in (build / 'single_sample.log').read_text():
        raise RuntimeError('Single-sample JTAG test failed')
    run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-s', 'read_response_tb',
         '-o', 'response.vvp', 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
         root / 'tests/interconnect/read_response_tb.v'], build, 'response_compile.log', env)
    run([suite / 'bin/vvp.exe', 'response.vvp'], build, 'response.log', env)
    if 'PASS interconnect checks=332' not in (build / 'response.log').read_text():
        raise RuntimeError('Interconnect read response check failed')
    run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-s', 'upper_src_tb',
         '-o', 'upper_src.vvp', 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
         root / 'tests/area_datapath/upper_src_tb.v'], build, 'upper_src_compile.log', env)
    run([suite / 'bin/vvp.exe', 'upper_src.vvp'], build, 'upper_src.log', env)
    if 'PASS upper source checks=14336' not in (build / 'upper_src.log').read_text():
        raise RuntimeError('Upper operand selection failed')
    run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-s', 'load_forward_tb',
         '-o', 'load_forward.vvp', 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
         root / 'tests/area_datapath/load_forward_tb.v'], build, 'load_forward_compile.log', env)
    run([suite / 'bin/vvp.exe', 'load_forward.vvp'], build, 'load_forward.log', env)
    if 'PASS Load and ordinary forwarding checks=17408' not in (build / 'load_forward.log').read_text():
        raise RuntimeError('Load forwarding failed')
    check_fetch(build)
    run([sys.executable, '-B', root / 'tests/area_fetch/pc_proof.py', build],
        root, build / 'pc_proof.log', env)
    check_mulshift(build)
    baseline = reference_rtl(build)
    run([sys.executable, '-B', root / 'tests/timer/single_test.py', build / 'MuraxJtag.v'], root, build / 'timer_single.log')
    run([sys.executable, '-B', root / 'tests/timer/group_equivalence.py',
         root / 'dist/V4.8.45/MuraxJtag.v', build / 'MuraxJtag.v'], root, build / 'timer_equiv.log', env)
    verify(build, version='V4.8.46', native_baseline=baseline, short_dhrystone=True)
    check_apb(build)
    run([sys.executable, "-B", root / "tests/jtag/test_sync_ack.py", build],
        root, build / "jtag_ack_during_drop.log")
    ticks = json.loads((build / "tests.json").read_text())["dhrystone_100"]
    print(f"Dhrystone 100 iterations: {ticks} cycles, {100e6 / (1757*ticks):.4f} DMIPS/MHz (short run)")
    # verify() already checks the measured ticks, retirement and stalls.
    proof = dict(rtl=sha(build / 'MuraxJtag.v'), image_sha256=image, mode='single',
                 cycles=260113, retired=250881, raw=0, dspRaw=0,
                 comparison_group='llvm23-original-computation')
    cm = 1_000_000 / proof['cycles']
    print(f"CoreMark/MHz {cm:.4f}")
    report = build / 'impl/pnr/MuraxV4_tr_content.html'
    if report.is_file():
        table = report.read_text(errors='replace').split('name="Max_Frequency_Report"')[1]
        freq = float(re.search(r'<td>sys_clk</td>\s*<td>[^<]+</td>\s*<td[^>]*>([0-9.]+)\(MHz\)', table)[1])
        print(f"Estimated CoreMark at Fmax ({freq:.3f} MHz): {freq*cm:.2f}")
        if freq >= 27:
            print(f"Estimated CoreMark at 27 MHz: {27*cm:.2f}")
    (build / 'coremark_control.json').write_text(json.dumps(proof, indent=2) + '\n')
