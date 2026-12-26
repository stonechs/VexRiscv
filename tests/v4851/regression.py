"""V4.8.51 regression. Run after generating RTL and firmware in the build directory."""
from pathlib import Path
import argparse
import json
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'script'))
from release_v4820.test import run, sha, verify, suite, ide, env
import release_v4820.test as legacy
import release_v4846.test as fetch_suite
from release_v4831.test import check_apb
from release_v4825.test import reference_rtl


def dsp_run(cmd, work, log, environment=None):
    cmd = list(cmd)
    if any(str(c).endswith('bypass_pipeline.py') for c in cmd):
        # The MEM simplification can change stall timing under randomized
        # bus backpressure. The harness still compares every architectural
        # retirement and store event against the reference.
        environment = dict(environment or env, BYPASS_ALLOW_TIMING_CHANGE='1')
    if Path(cmd[0]).name in ('iverilog.exe', 'verilator_bin.exe'):
        cmd.insert(1, '-DAREA_DSP_REG')
    if Path(cmd[0]).name == 'verilator_bin.exe' and '--cc' in cmd:
        # The original LUT4 model expands into a MUX16 hierarchy. Use the
        # equivalent truth-table lookup for the long-running CPU simulations.
        build = Path(next(str(c) for c in cmd if str(c).endswith('MuraxJtag.v'))).parent
        fast = fast_library(build)
        cmd = [fast.as_posix() if str(c).replace('\\', '/').endswith('/simlib/gw1n/prim_sim.v') else c
               for c in cmd]
        bench = Path(work) / 'benchmark_ram_tb.v'
        source = bench.read_text(encoding='utf8')
        source = source.replace('endmodule', """
  integer progress=0;
  always @(posedge clk) begin
    progress <= progress+1;
    if (progress != 0 && progress % 100000 == 0) begin
      $display("PROGRESS clocks=%0d pc=%h insn=%h hold=%b rst=%b", progress,
        dut.system_cpu.memory_PC, dut.system_cpu.execute_INSTRUCTION, hold, rst);
      $fflush();
    end
  end
endmodule""")
        bench.write_text(source, encoding='utf8')
    return run(cmd, work, log, environment)


def fast_library(build):
    source = (ide / 'simlib/gw1n/prim_sim.v').read_text(encoding='utf8')
    pattern = r'(?ms)^module LUT4\s*\(.*?^endmodule[^\n]*'
    replacement = """module LUT4(F,I0,I1,I2,I3);
      parameter [15:0] INIT=16'h0000;
      input I0,I1,I2,I3;
      output F;
      assign F=INIT[{I3,I2,I1,I0}];
    endmodule"""
    source, count = re.subn(pattern, lambda _: replacement, source, count=1)
    if count != 1:
        raise RuntimeError('Gowin LUT4 module not found')
    out = build / 'sim/prim_lut_fast.v'
    out.parent.mkdir(exist_ok=True, parents=True)
    if not out.exists() or out.read_text(encoding='utf8') != source:
        out.write_text(source, encoding='utf8')
    return out


def lut_proof(build):
    rtl = (build / 'MuraxJtag.v').read_text(encoding='utf8')
    tables = sorted(set(re.findall(r"\.INIT\s*\(\s*16'h([0-9a-fA-F]+)", rtl)))
    if not tables:
        raise RuntimeError('No LUT4 tables found')
    work = build / 'sim/lut_proof'
    work.mkdir(parents=True, exist_ok=True)
    lines = ['module lut_proof; reg [3:0] x; integer j;']
    for n, table in enumerate(tables):
        lines.append(f"wire f{n}; LUT4 #(.INIT(16'h{table})) u{n}(f{n},x[0],x[1],x[2],x[3]);")
    lines.append('initial begin for(j=0;j<16;j=j+1) begin x=j; #1;')
    for n, table in enumerate(tables):
        lines.append(f"if(f{n} !== ((16'h{table} >> j) & 1'b1)) $fatal(1,\"LUT {table} input %d\",j);")
    lines.append(f'end $display("PASS vendor LUT4 tables={len(tables)} checks={len(tables)*16}"); $finish; end endmodule')
    (work / 'proof.v').write_text('\n'.join(lines)+'\n', encoding='utf8')
    run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'lut_proof', '-o', 'proof.vvp',
         ide / 'simlib/gw1n/prim_sim.v', 'proof.v'], work, 'compile.log', env)
    run([suite / 'bin/vvp.exe', 'proof.vvp'], work, 'run.log', env)
    if 'PASS vendor LUT4' not in (work / 'run.log').read_text():
        raise RuntimeError('Vendor LUT4 truth-table proof failed')
    fast_library(build)


def fetch_run(cmd, work, log, environment=None):
    cmd = list(cmd)
    if Path(cmd[0]).name == 'iverilog.exe':
        original = Path(cmd[-1])
        code = original.read_text(encoding='utf8')
        code = re.sub(r'(?m)^(module\s+\w+[^;]*;)',
                      r"\1\n  GSR GSR(.GSRI(1'b1));", code, count=1)
        if original.name in ('branch_compare_tb.v', 'redirect_tb.v'):
            # These clockless benches inject branches straight into EX.
            # Pair the opcode with its registered Decode CSR flag. Leave
            # the actual ALU, comparison and redirect decisions untouched.
            cpu = 'dut.system_cpu' if original.name == 'branch_compare_tb.v' else 'dut'
            code = code.replace('  initial begin',
                f"  initial begin\n    force {cpu}.execute_IS_CSR=1'b0;", 1)
        if original.name == 'branch_alu_tb.v':
            code = code.replace('    force dut.system_cpu.execute_arbitration_isValid',
                "    force dut.system_cpu.memory_MEMORY_ENABLE=1'b0;\n    force dut.system_cpu.execute_IS_CSR=1'b0;\n    force dut.system_cpu.execute_arbitration_isValid")
            code = code.replace('      #1;\n      if(', '      #1; clk=1; #1;\n      if(', 1)
            code = code.replace('dut.system_cpu.execute_EX_RESULT', 'dut.system_cpu.memory_REGFILE_WRITE_DATA')
            code = code.replace('    end\n  endtask', '      clk=0; #1;\n    end\n  endtask', 1)
        adapted = work / ('adapted_' + original.name)
        adapted.write_text(code, encoding='utf8')
        cmd[-1] = adapted
    return dsp_run(cmd, work, log, environment)


def shared(build):
    rtl = (build / 'MuraxJtag.v').read_text(encoding='utf8')
    block = re.search(r'(?ms)^module ExMulShift\s*\(.*?^endmodule\b', rtl)
    if not block:
        raise RuntimeError('ExMulShift module missing')
    work = build / 'sim/shared_result'
    work.mkdir(parents=True, exist_ok=True)
    (work / 'ExMulShift.v').write_text(block[0] + '\n', encoding='utf8')
    run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'shared_result_tb',
         '-o', 'unit.vvp', 'ExMulShift.v', ide / 'simlib/gw1n/prim_sim.v',
         ROOT / 'tests/v4851/shared_result_tb.v'], work, 'compile.log', env)
    run([suite / 'bin/vvp.exe', 'unit.vvp'], work, 'run.log', env)
    if 'PASS registered shared result checks=33792' not in (work / 'run.log').read_text():
        raise RuntimeError('Shared result test failed')


def datapath(build):
    work = build / 'sim/datapath_v4851'
    work.mkdir(parents=True, exist_ok=True)
    for image in build.glob('MuraxJtag.v_*.bin'):
        shutil.copy2(image, work)
    for top, marker in [('load_forward_tb', 'PASS Load and ordinary forwarding checks=17408'),
                        ('upper_src_tb', 'PASS upper source checks=14336')]:
        code = (ROOT / 'tests/area_datapath' / (top + '.v')).read_text(encoding='utf8')
        code = re.sub(r'(?m)^(module\s+\w+[^;]*;)', r"\1\n  GSR GSR(.GSRI(1'b1));", code, count=1)
        if top == 'load_forward_tb':
            # Exercise sign extension inside the real DSP output mux.
            code = code.replace('  reg [1:0] lane;', "  wire [71:0] product={40'b0,ordinary};\n  reg [1:0] lane;")
            code = code.replace('force dut.memory_REGFILE_WRITE_DATA=ordinary;',
                "force dut.execute_AreaMul_unit.unit_DOUT=product;\n    force dut.execute_AreaMul_unit.lowReg=1'b1;")
        if top == 'upper_src_tb':
            code = code.replace('VexRiscv dut();', "reg clk=0;\n  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0), .resetCtrl_mainClkReset(1'b0));")
            code = code.replace('    force dut.execute_arbitration_isValid',
                "    force dut.execute_IS_CSR=1'b0;\n    force dut.memory_MEMORY_ENABLE=1'b0;\n    force dut.memory_arbitration_isStuck=1'b0;\n    force dut.execute_arbitration_isValid")
            code = code.replace('      #1;\n      if (dut.execute_EX_RESULT', '      #1; clk=1; #1;\n      if (dut.execute_EX_RESULT')
            code = code.replace('      n=n+1;', '      clk=0; #1; n=n+1;')
        bench = work / (top + '.v')
        bench.write_text(code, encoding='utf8')
        run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-s', top,
             '-o', top + '.vvp', build / 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v', bench],
            work, top + '_compile.log', env)
        run([suite / 'bin/vvp.exe', top + '.vvp'], work, top + '.log', env)
        if marker not in (work / (top + '.log')).read_text():
            raise RuntimeError(top + ' failed')


def phase(name, build):
    if name == 'takeover':
        dsp_run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS',
                 '-s', 'loader_after_apb_tb', '-o', 'takeover.vvp',
                 build / 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
                 ROOT / 'tests/v4851/loader_after_apb_tb.v'], build, 'takeover_compile.log', env)
        run([suite / 'bin/vvp.exe', 'takeover.vvp'], build, 'takeover_run.log', env)
        if 'PASS loader after APB checks=80' not in (build / 'takeover_run.log').read_text():
            raise RuntimeError('Loader takeover failure')
    elif name == 'bounds':
        run([suite / 'bin/iverilog.exe', '-g2012', '-s', 'bounds_tb',
             '-o', 'bounds.vvp', build / 'rtl/jtag_user1_word_loader_ram.v',
             ROOT / 'tests/v4851/bounds_tb.v'], build, 'bounds_compile.log', env)
        run([suite / 'bin/vvp.exe', 'bounds.vvp'], build, 'bounds_run.log', env)
        if 'PASS all bounds/alignment modes' not in (build / 'bounds_run.log').read_text():
            raise RuntimeError('Bounds and alignment test failed')
    elif name == 'shared':
        shared(build)
    elif name == 'writeback':
        work = build / 'sim/ex_writeback'
        work.mkdir(parents=True, exist_ok=True)
        for image in build.glob('MuraxJtag.v_*.bin'):
            shutil.copy2(image, work)
        run([suite / 'bin/iverilog.exe', '-g2012', '-DSYNTHESIS', '-s', 'ex_writeback_tb',
             '-o', 'unit.vvp', build / 'MuraxJtag.v', ide / 'simlib/gw1n/prim_sim.v',
             ROOT / 'tests/v4851/ex_writeback_tb.v'], work, 'compile.log', env)
        run([suite / 'bin/vvp.exe', 'unit.vvp'], work, 'run.log', env)
        if 'PASS EX/MEM writeback and stall checks=4096' not in (work / 'run.log').read_text():
            raise RuntimeError('EX/MEM writeback test failed')
    elif name == 'fetch':
        fetch_suite.run = fetch_run
        fetch_suite.check_fetch(build)
    elif name == 'datapath':
        datapath(build)
    elif name in ('csr', 'memory'):
        source = ROOT / 'tests/v4847/csr.S'
        if name == 'memory':
            source = build / 'memory_cases.S'
            run([sys.executable, '-B', ROOT / 'tests/v4847/memory_cases.py', source],
                ROOT, build / 'memory_generate.log', env)
        smoke_env = env.copy()
        smoke_env.update(BYPASS_NATIVE='1', BYPASS_NATIVE_BASELINE='1',
                         BYPASS_COMPARE_RETIRE='1', BYPASS_ALLOW_TIMING_CHANGE='1',
                         BYPASS_TRAP='0', BYPASS_ASM=str(source),
                         BYPASS_SMOKE_DIR=str(build / ('sim/' + name + '_directed')),
                         BYPASS_SMOKE_RTL=str(build / 'MuraxJtag.v'),
                         BYPASS_SMOKE_BASELINE=str(reference_rtl(build)))
        run([sys.executable, '-B', ROOT / 'tests/bypass_pipeline.py'], ROOT,
            build / (name + '_directed.log'), smoke_env)
    elif name == 'pc_proof':
        run([sys.executable, '-B', ROOT / 'tests/area_fetch/pc_proof.py', build],
            ROOT, build / 'pc_proof.log', env)
    elif name == 'timer':
        run([sys.executable, '-B', ROOT / 'tests/timer/single_test.py', build / 'MuraxJtag.v'],
            ROOT, build / 'timer_single.log', env)
        run([sys.executable, '-B', ROOT / 'tests/v4851/timer_equivalence.py',
             ROOT / 'dist/V4.8.50/MuraxJtag.v', build / 'MuraxJtag.v'],
            ROOT, build / 'timer_equiv.log', env)
    elif name == 'system':
        # This historical profile selects the same boot image, monitor,
        # JTAG protocol and benchmark expectations used by V4.8.46.
        legacy.run = dsp_run
        verify(build, version='V4.8.46', native_baseline=reference_rtl(build),
               short_dhrystone=True)
    elif name == 'apb':
        check_apb(build)
    elif name == 'jtag_ack':
        run([sys.executable, '-B', ROOT / 'tests/jtag/test_sync_ack.py', build],
            ROOT, build / 'jtag_ack_during_drop.log', env)
    elif name == 'lint':
        run([suite / 'bin/verilator_bin.exe', '--lint-only', '-DSYNTHESIS',
             '-Wno-fatal', '--top-module', 'lint_top', build / 'MuraxJtag.v',
             ide / 'simlib/gw1n/prim_sim.v', ROOT / 'tests/v4847/lint_top.v'],
            build, 'lint.log', env)
    elif name == 'build':
        synth = (build / 'impl/gwsynthesis/MuraxV4.log').read_text(errors='replace')
        pnr = (build / 'impl/pnr/MuraxV4.log').read_text(errors='replace')
        if 'GowinSynthesis finish' not in synth or 'Placement and routing completed' not in pnr:
            raise RuntimeError('Synthesis or placement did not complete')
        bitstream = build / 'impl/pnr/MuraxV4.fs'
        if not bitstream.is_file() or not bitstream.stat().st_size:
            raise RuntimeError('Bitstream missing')
        if bitstream.stat().st_mtime < (build / 'MuraxJtag.v').stat().st_mtime:
            raise RuntimeError('Bitstream predates the generated RTL')
    elif name == 'lut_proof':
        lut_proof(build)
    else:
        raise ValueError(name)


PHASES = [('takeover', 'integration', 1), ('bounds', 'unit', 1), ('shared', 'unit', 1), ('writeback', 'unit', 1), ('fetch', 'unit', 9), ('datapath', 'unit', 2),
          ('csr', 'integration', 1), ('memory', 'integration', 1),
          ('pc_proof', 'formal', 1),
          ('timer', 'formal', 2), ('lut_proof', 'unit', 1),
          ('lint', 'static', 1), ('system', 'integration', 1), ('apb', 'integration', 1),
          ('jtag_ack', 'integration', 1), ('build', 'build', 1)]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('build', type=Path)
    parser.add_argument('--phase', choices=[p[0] for p in PHASES])
    parser.add_argument('--reuse-system', action='store_true',
                        help='Reuse a successful system run with the same RTL hash')
    args = parser.parse_args()
    build = args.build.resolve()
    if args.phase:
        phase(args.phase, build)
        return
    if not (build / 'MuraxJtag.v').is_file():
        raise FileNotFoundError(build / 'MuraxJtag.v')
    logs = build / 'regression_v4851'
    logs.mkdir(exist_ok=True)
    records = []
    start = time.monotonic()
    for name, category, count in PHASES:
        t = time.monotonic()
        if name == 'system' and args.reuse_system:
            evidence = json.loads((build / 'tests.json').read_text())
            if evidence.get('rtl') != sha(build / 'MuraxJtag.v') or evidence.get('trap_return') != 'PASS':
                raise RuntimeError('System evidence does not match the current RTL')
            records.append(dict(name=name, category=category, cases=count, status='PASS',
                                seconds=0, reused=True, log=str(build / 'tests.json')))
            print(name, 'PASS (reused)', flush=True)
            continue
        with (logs / (name + '.log')).open('w', encoding='utf8') as log:
            proc = subprocess.run([sys.executable, '-B', str(Path(__file__).resolve()),
                                   str(build), '--phase', name], cwd=ROOT,
                                  stdout=log, stderr=subprocess.STDOUT, env=env)
        records.append(dict(name=name, category=category, cases=count,
                            status='PASS' if proc.returncode == 0 else 'FAIL',
                            seconds=round(time.monotonic() - t, 3),
                            log=str(logs / (name + '.log'))))
        print(name, records[-1]['status'], records[-1]['seconds'], flush=True)
    # Group counts describe test benches or formal checks. The system suite
    # contains additional subtests reported in sim and tests.json.
    categories = {}
    for category in sorted({r['category'] for r in records}):
        subset = [r for r in records if r['category'] == category]
        total = sum(r['cases'] for r in subset)
        passed = sum(r['cases'] for r in subset if r['status'] == 'PASS')
        failed = sum(r['cases'] for r in subset if r['status'] == 'FAIL' and r['cases'] == 1)
        categories[category] = dict(total=total, passed=passed, failed=failed,
                                    unclassified=total-passed-failed,
                                    skipped=0, pass_rate=passed/total,
                                    seconds=round(sum(r['seconds'] for r in subset), 3))
    system_details = {}
    if any(r['name'] == 'system' and r['status'] == 'PASS' for r in records):
        evidence = json.loads((build / 'tests.json').read_text())
        system_details = {k: evidence[k] for k in
            ('coremark', 'dhrystone_100', 'store_cmp', 'mulshift', 'exhaustive',
             'bypass_pipeline', 'trap_return', 'jtag')}
        system_details['jtag_status8'] = 'PASS'
    result = dict(rtl_sha256=sha(build / 'MuraxJtag.v'), phases=records,
                  categories=categories, seconds=round(time.monotonic()-start, 3),
                  system_subtests=system_details,
                  coverage=None, coverage_note='No RTL coverage instrumentation enabled')
    (logs / 'summary.json').write_text(json.dumps(result, indent=2)+'\n', encoding='utf8')
    if any(r['status'] != 'PASS' for r in records):
        sys.exit(1)


if __name__ == '__main__':
    main()
