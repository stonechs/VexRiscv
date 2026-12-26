"""Validate V4.8.20 from checked-in inputs. No hardware access."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

root=Path(__file__).resolve().parents[2]
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def run(cmd,work,log,env=None):
    with (work/log).open('w') as f:
        subprocess.run(list(map(str,cmd)),cwd=work,env=env,stdout=f,
                       stderr=subprocess.STDOUT,check=True,timeout=600)

prog=Path(os.environ['LOCALAPPDATA'])/'Programs'
ide=Path(os.environ.get('GOWIN_IDE',prog/'GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE'))
suite=Path(os.environ.get('OSS_CAD_SUITE',prog/'oss-cad-suite/oss-cad-suite'))
msys=Path(os.environ.get('MSYS_ROOT',prog/'msys64'))
gcc=Path(os.environ.get('RISCV_BIN','D:/toolsbig/riscv/xpack-riscv-none-elf-gcc-15.2.0-1/bin'))
env=os.environ.copy()
env['PATH']=';'.join([str(suite/'bin'),str(suite/'lib'),str(msys/'ucrt64/bin'),str(msys/'usr/bin'),env['PATH']])
env['VERILATOR_ROOT']=(suite/'share/verilator').as_posix()
def read(name):
    return (root/name).read_text(encoding='utf-8-sig')
def directed():
    # Construct expected store lanes and signed/unsigned comparisons independently.
    code=['.section .text.start,"ax",@progbits','.global _start','_start:','li s0,0x2100','li s1,0x89abcdef','li s2,0x76543210']
    for op,n in [('sb',1),('sh',2),('sw',4)]:
        for off in range(0,4,n):
            mask=(1<<(8*n))-1
            exp=(0x76543210 & ~(mask<<(8*off))) | ((0x89abcdef&mask)<<(8*off))
            code+=['sw s2,0(s0)',f'{op} s1,{off}(s0)','lw t0,0(s0)',f'li t1,{exp:#x}','bne t0,t1,fail']
    for a in [-2147483648,-1,0,1,2147483647]:
        for b in [-2147483648,-1,0,1,2147483647]:
            code+=[f'li t0,{a}',f'li t1,{b}']
            for suffix,lt in [('',a<b),('u',(a&0xffffffff)<(b&0xffffffff))]:
                code+=[f'slt{suffix} t2,t0,t1',f'li t3,{int(lt)}','bne t2,t3,fail',f'b{"ge" if lt else "lt"}{suffix} t0,t1,fail']
            if -2048<=b<2048:
                code+=[f'slti t2,t0,{b}',f'li t3,{int(a<b)}','bne t2,t3,fail',f'sltiu t2,t0,{b}',f'li t3,{int((a&0xffffffff)<(b&0xffffffff))}','bne t2,t3,fail']
    return '\n'.join(code+['li t1,0x80000001','j finish','fail: li t1,0x40000001','finish: li t0,0x2000','sw t1,0(t0)','1: j 1b',''])
def verify(d, version='V4.8.20', native_baseline=None, short_dhrystone=False):
    rtl_hash=sha(d/'MuraxJtag.v')
    dsp_flags=['-DAREA_DSP_REG'] if version=='V4.8.26' else []
    if sha(d/'MuraxJtag.v_toplevel_system_instructionRam_ram.bin') != sha(root/'src/v4819/MuraxJtag.v_toplevel_system_instructionRam_ram.bin'):
        raise RuntimeError('Boot image differs from V4.8.19')
    # Starting with V4.8.22, the synchronous register file also has a
    # generated memory image. Resolve it beside the RTL, never from a stale run.
    rf_image = d / 'MuraxJtag.v_toplevel_system_cpu_RegFilePlugin_regFile.bin'
    uses_rf_image = rf_image.name in (d / 'MuraxJtag.v').read_text()
    if uses_rf_image and rf_image.read_text().splitlines() != ['0' * 32] * 32:
        raise RuntimeError('Expected a zero-initialized 32 x 32 register file')
    bench=d/'sim'
    bench.mkdir(exist_ok=True)
    (bench/'benchmark_ram_tb.v').write_text(read('tests/benchmarks/benchmark_ram_tb.v').replace("io_gpioA_read(32'd0)","io_gpioA_read(1'b0)"))
    tb=bench/'benchmark_ram_tb.v'
    monitor=read('script/release_v4820/monitor.vh')
    if version in ('V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46'):
        monitor = read('script/release_v4830/monitor.vh') + '\n' + read('script/release_v4830/apb_monitor.vh')
    if version == 'V4.8.29':
        monitor += '\n' + read('script/release_v4829/apb_monitor.vh')
    tb.write_text(tb.read_text().replace('  task read_word',monitor+'  task read_word'))
    (bench/'make_cases.py').write_text(read('tests/mulshift/make_cases.py'))
    (bench/'split.ld').write_text(read('script/release_v442/split4k.ld'))
    (bench/'prepare.py').write_text(read('script/harvard/prepare_split4k.py'))
    run([sys.executable,'-B','make_cases.py','cases.inc'],bench,'gen.log')
    for case,source in [('store_cmp',directed()),('mulshift',read('tests/mulshift/directed.S').replace('0xd0000000','0x00002000')),('exhaustive',read('tests/v28_pipeline_shift/exhaustive.S').replace('0xf0030000','0x00002000'))]:
        (bench/(case+'.S')).write_text(source)
        run([gcc/'riscv-none-elf-gcc.exe','-march=rv32im','-mabi=ilp32','-mno-relax','-nostdlib','-Wl,--no-relax','-T','split.ld',case+'.S','-o',case+'.elf'],bench,case+'.build.log')
        run([gcc/'riscv-none-elf-objcopy.exe','-O','binary',case+'.elf',case+'.bin'],bench,case+'.copy.log')
    run([suite/'bin/verilator_bin.exe','-DSYNTHESIS',*dsp_flags,'--cc','--timing','--main','--exe','--Mdir','obj','--top-module','benchmark_ram_tb','-Wno-fatal',(d/'MuraxJtag.v').as_posix(),(ide/'simlib/gw1n/prim_sim.v').as_posix(),'benchmark_ram_tb.v'],bench,'verilate.log',env)
    # Bound peak memory on the 8 GiB build host for the LUT-based timer.
    jobs = '-j1' if version in ('V4.8.45','V4.8.46') else '-j3'
    run([msys/'usr/bin/make.exe','-C','obj','-f','Vbenchmark_ram_tb.mk',jobs,'USER_CPPFLAGS=-std=gnu++17'],bench,'compile.log',env)
    results={}
    expected=({'coremark':260113,'dhrystone_100':38215,'dhrystone_50000':19150015}
              if version in ('V4.8.23','V4.8.24','V4.8.25','V4.8.26','V4.8.27','V4.8.28','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46') else {'coremark':261142,'dhrystone_100':39416,'dhrystone_50000':19750016})
    if version in ('V4.8.30','V4.8.31'):
        expected = {'coremark': 342367, 'dhrystone_100': 38215, 'dhrystone_50000': 19150015}
    if short_dhrystone:
        del expected['dhrystone_50000']
    for case in [*expected,'store_cmp','mulshift','exhaustive']:
        test=bench/case
        test.mkdir(exist_ok=True)
        direct=case not in expected
        image=(bench if direct else d/'firmware')/(case+'.bin')
        run([sys.executable,'-B','prepare.py',image,case],bench,case+'.prep.log')
        shutil.copy2(d/'MuraxJtag.v_toplevel_system_instructionRam_ram.bin',test)
        if uses_rf_image:
            shutil.copy2(rf_image, test)
        run([bench/'obj/Vbenchmark_ram_tb.exe']+(['+DIRECTED'] if direct else []),test,'sim.log',env)
        value=int(re.search('PASS benchmark cycles=([0-9]+)',(test/'sim.log').read_text())[1])
        if not direct and value!=expected[case]: raise ValueError((case,value,expected[case]))
        if not direct:
            prof=re.search(r'PROFILE ticks=(\d+) retired=(\d+) raw=(\d+) dspRaw=(\d+)',(test/'sim.log').read_text())
            retired={'coremark':250881,'dhrystone_100':36213,'dhrystone_50000':18150013}
            if version in ('V4.8.30','V4.8.31'):
                retired['coremark'] = 328098
            if not prof or tuple(map(int,prof.groups())) != (value,retired[case],0,0):
                raise ValueError(f"Unexpected pipeline counters for {case}")
        results[case]='PASS' if direct else value
        print(d.name,case,results[case],flush=True)
    top='jtag_user1_word_loader_sync_tb'
    run([suite/'bin/iverilog.exe','-g2012','-DSYNTHESIS',*dsp_flags,'-s',top,'-P',top+'.RAM_RESULTS=1',
         '-P',top+('.USER2_SCAN_WIDTH=8' if version in ('V4.8.24','V4.8.25','V4.8.26','V4.8.27','V4.8.28','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46') else '.USER2_SCAN_WIDTH=32'),'-P',top+'.USER2_SYS_SYNC=1','-o','sim/jtag.vvp',
         'MuraxJtag.v',ide/'simlib/gw1n/prim_sim.v','rtl/jtag_user1_word_loader_ram.v',
         'rtl/jtag_user1_word_loader_sync_ip.v',root/('tests/jtag/murax_jtag_status8_tb.v' if version in ('V4.8.24','V4.8.25','V4.8.26','V4.8.27','V4.8.28','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46') else 'tests/jtag/murax_jtag_sync_tb.v')],d,'sim/jtag_compile.log',env)
    run([suite/'bin/vvp.exe','sim/jtag.vvp'],d,'sim/jtag.log',env)
    if 'PASS USER1 CPU result RAM read after HOLD' not in (bench/'jtag.log').read_text():
        raise RuntimeError('JTAG readback failed')
    if version in ('V4.8.24','V4.8.25','V4.8.26','V4.8.27','V4.8.28','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46'):
        run([suite/'bin/iverilog.exe','-g2012','-DSYNTHESIS',*dsp_flags,'-s',top,'-P',top+'.USER2_SCAN_WIDTH=8',
             '-P',top+'.USER2_SYS_SYNC=1','-o','sim/status8.vvp','MuraxJtag.v',
             ide/'simlib/gw1n/prim_sim.v','rtl/jtag_user1_word_loader_ram.v',
             'rtl/jtag_user1_word_loader_sync_ip.v',root/'tests/jtag/murax_jtag_status8_tb.v'],
            d,'sim/status8_compile.log',env)
        run([suite/'bin/vvp.exe','sim/status8.vvp'],d,'sim/status8.log',env)
        if 'PASS USER2 status and USER1 address boundaries' not in (bench/'status8.log').read_text():
            raise RuntimeError('USER2 status or address boundary test failed')
    smoke_dir=bench/'bypass_pipeline'
    smoke_env=env.copy()
    if version in ('V4.8.23','V4.8.24','V4.8.25','V4.8.26','V4.8.27','V4.8.28','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46'):
        smoke_env['BYPASS_ALLOW_TIMING_CHANGE']='0' if version in ('V4.8.26','V4.8.29','V4.8.30','V4.8.31','V4.8.32','V4.8.33','V4.8.34','V4.8.35','V4.8.36','V4.8.37','V4.8.38','V4.8.39','V4.8.40','V4.8.41','V4.8.42','V4.8.43','V4.8.44','V4.8.45','V4.8.46') else '1'
        smoke_env['BYPASS_RAS_DIRECTED']='1'
    smoke_env['BYPASS_NATIVE']='1'
    smoke_env['BYPASS_TRAP']='0'
    smoke_env['BYPASS_COMPARE_RETIRE']='1'
    smoke_env['BYPASS_SMOKE_DIR']=str(smoke_dir)
    smoke_env['BYPASS_SMOKE_RTL']=str(d/'MuraxJtag.v')
    smoke_env['BYPASS_SMOKE_BASELINE']=str(native_baseline or root/'src/v4819/MuraxJtag.v')
    smoke_env['BYPASS_NATIVE_BASELINE']='1' if native_baseline else '0'
    run([sys.executable,'-B',root/'tests/bypass_pipeline.py'],root,bench/'bypass_pipeline_runner.log',smoke_env)
    smoke_log=(smoke_dir/'candidate'/'run.log').read_text()
    if 'PASS clocks=' not in smoke_log or not re.search(r'memPriority=[1-9]',smoke_log):
        raise RuntimeError('Bypass pipeline smoke test failed')
    results['bypass_pipeline']='PASS'
    smoke_env['BYPASS_TRAP']='1'
    smoke_env['BYPASS_SMOKE_DIR']=str(bench/'trap')
    run([sys.executable,'-B',root/'tests/bypass_pipeline.py'],root,bench/'trap_runner.log',smoke_env)
    results['trap_return']='PASS'
    results['jtag']='PASS'
    if sha(d/'MuraxJtag.v')!=rtl_hash:
        raise RuntimeError('Generated RTL changed during regression')
    if uses_rf_image:
        results['register_file_sha256'] = sha(rf_image)
    results['rtl']=rtl_hash
    (d/'tests.json').write_text(json.dumps(results,indent=2))
    print(f'PASS {version} JTAG, benchmarks, bypass pipeline and trap return')

if __name__=='__main__':
    verify(root/'build/v4820_soc')
