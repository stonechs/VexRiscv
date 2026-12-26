from pathlib import Path
import os, shutil, subprocess, sys
root=Path(__file__).resolve().parents[1]
here=Path(os.environ.get('BYPASS_SMOKE_DIR',root/'build/bypass_smoke')).resolve()
here.mkdir(parents=True,exist_ok=True)
native='BYPASS_SMOKE_RTL' not in os.environ or os.environ.get('BYPASS_NATIVE')=='1'
rtl=Path(os.environ.get('BYPASS_SMOKE_RTL',root/'build/v4823_soc/MuraxJtag.v')).resolve()
baseline=Path(os.environ.get('BYPASS_SMOKE_BASELINE',root/('src/v4819/MuraxJtag.v' if native else 'src/v4816/MuraxJtag.v'))).resolve()
if not rtl.is_file():
    raise FileNotFoundError(f'{rtl} missing. Run ./build.ps1 -GenerateOnly first.')
prog=Path(os.environ['LOCALAPPDATA'])/'Programs'
ide=Path(os.environ.get('GOWIN_IDE',prog/'GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE'))
suite=Path(os.environ.get('OSS_CAD_SUITE',prog/'oss-cad-suite/oss-cad-suite'))
msys=Path(os.environ.get('MSYS_ROOT',prog/'msys64'))
gcc=Path(os.environ.get('RISCV_BIN','D:/toolsbig/riscv/xpack-riscv-none-elf-gcc-15.2.0-1/bin'))
env=os.environ.copy()
env['PATH']=';'.join([str(suite/'bin'),str(suite/'lib'),str(msys/'ucrt64/bin'),str(msys/'usr/bin'),env['PATH']])
def run(cmd,cwd,log):
    with (cwd/log).open('w') as f:
        subprocess.run(list(map(str,cmd)),cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT,check=True,timeout=600)
tb=(root/'tests/bypass_pipeline_tb.v').read_text()
asm=['.section .text.start,"ax",@progbits','.global _start','_start:',
     'li s0,0x2100','li s1,0x12345678','sw s1,0(s0)']
def check(reg,val):
    asm.extend([f'li t6,{val & 0xffffffff:#x}',f'bne {reg},t6,fail'])
# Explicit instruction sequences preserve producer/consumer spacing.
for gap in range(4):
    for port in ('rs1','rs2','both'):
        for producer,val in [('alu',17),('load',0x12345678),('mul',42),('shift',48),('link',None)]:
            asm+=['li a0,6','li a1,7']
            if producer=='alu': asm+=['addi a2,zero,17']
            elif producer=='load': asm+=['lw a2,0(s0)']
            elif producer=='mul': asm+=['mul a2,a0,a1']
            elif producer=='shift': asm+=['slli a2,a0,3']
            else:
                label=f'link_{gap}_{port}'
                asm += [f'jal a2,{label}',f'{label}:']
            asm+=['addi zero,zero,0']*gap
            if port=='rs1': asm+=['add a3,a2,a1']
            elif port=='rs2': asm+=['add a3,a1,a2']
            else: asm+=['add a3,a2,a2']
            if val is not None: check('a3',val*2 if port=='both' else val+7)
            else:
                asm+= [f'la t5,{label}', 'add t5,t5,t5' if port=='both' else 'addi t5,t5,7','bne a3,t5,fail']
# Older and younger writers to the same rd, with independent second source.
for op,expected in [('addi a2,zero,31',31),('lw a2,0(s0)',0x12345678),('mul a2,a0,a1',42)]:
    asm+=['li a0,6','li a1,7','addi a2,zero,11',op,'addi a4,zero,9','add a3,a2,a4']
    check('a3',expected+9)
# Consecutive writers exercise MEM priority over the older WB value on each port.
for port in ('rs1','rs2','both'):
    for rd in ('a2','a5','t0','s2'):
        asm+= [f'addi {rd},zero,11',f'addi {rd},zero,23']
        asm+= [f'add a3,{rd},a1' if port=='rs1' else
               f'add a3,a1,{rd}' if port=='rs2' else f'add a3,{rd},{rd}']
        check('a3',46 if port=='both' else 30)
# Mixed sources from different pipeline ages.
asm+=['addi a2,zero,19','addi a4,zero,27','add a3,a2,a4']
check('a3',46)
asm+=['addi a2,zero,19','addi a4,zero,27','add a3,a4,a2']
check('a3',46)
# MEM holds the byte lane in the ALU result register while waiting for data.
# Consume each signed/unsigned subword immediately, including the high half.
pattern = bytes([0x81, 0x32, 0x7f, 0xa5])
asm += ['li t0,0xa57f3281', 'sw t0,8(s0)']
for op, size in [('lb',1), ('lbu',1), ('lh',2), ('lhu',2)]:
    for offset in range(0,4,size):
        value = int.from_bytes(pattern[offset:offset+size], 'little', signed=not op.endswith('u'))
        asm += [f'{op} a2,{8+offset}(s0)', 'addi a3,a2,1']
        check('a3', value+1)
# Load-use store data, store address, branch, JALR target and x0.
asm+=['lw a2,0(s0)','sw a2,4(s0)','lw a3,4(s0)']
check('a3',0x12345678)
asm+=['addi a2,s0,4','sw a1,0(a2)','lw a3,4(s0)']
check('a3',7)
asm+=['lw a2,4(s0)','beq a2,a1,1f','j fail','1:',
      'la a2,2f','jalr a3,0(a2)','j fail','2:','addi a4,a3,0',
      'addi zero,zero,123','add a3,zero,zero']
check('a3',0)
if os.environ.get('BYPASS_RAS_DIRECTED') == '1':
    # Wrong target, alternate link register, nested calls and nonzero offset.
    asm += ['jal ra,ras_wrong', 'j fail', 'ras_wrong:', 'la ra,ras_recovered',
            'jalr zero,0(ra)', 'j fail', 'ras_recovered:',
            'jal t0,ras_x5', 'j ras_nested_start', 'ras_x5:', 'jalr zero,0(t0)',
            'ras_nested_start:', 'jal ra,ras_outer', 'j ras_done',
            'ras_outer:', 'addi s2,ra,0', 'jal ra,ras_inner', 'addi ra,s2,0',
            'jalr zero,0(ra)', 'ras_inner:', 'jalr zero,0(ra)',
            'ras_done:', 'la a2,ras_offset', 'addi a2,a2,-4',
            'jalr zero,4(a2)', 'j fail', 'ras_offset:']
asm+=['li t1,0x80000001','li t0,0x2000','sw t1,0(t0)','3: j 3b',
      'fail: li t1,0x40000001','li t0,0x2000','sw t1,0(t0)','4: j 4b']
def call(cmd,cwd,log):
    run(cmd,cwd,log)
trap=os.environ.get('BYPASS_TRAP')=='1'
custom=os.environ.get('BYPASS_ASM')
(here/'hazards.S').write_text(Path(custom).read_text() if custom else
                              (root/'tests/area_trap.S').read_text() if trap else '\n'.join(asm)+'\n')
march='rv32im_zicsr' if trap or custom else 'rv32im'
call([gcc/'riscv-none-elf-gcc.exe','-march='+march,'-mabi=ilp32','-mno-relax','-nostdlib','-Wl,--no-relax','-T',root/'script/release_v442/split4k.ld','hazards.S','-o','hazards.elf'],here,'build.log')
call([gcc/'riscv-none-elf-objcopy.exe','-O','binary','hazards.elf','hazards.bin'],here,'copy.log')
b=(here/'hazards.bin').read_bytes()
assert len(b)<=8192
b=b.ljust(8192,b'\0')
(here/'rom.hex').write_text(''.join(b[i:i+4][::-1].hex()+'\n' for i in range(0,8192,4)))
# EX multiplication removes stalls. Compare architectural events in order
# when baseline and candidate cannot share a single cycle-by-cycle bus.
by_retire=native or os.environ.get('BYPASS_COMPARE_RETIRE')=='1'
streams=[]
timing=[]
for variant,candidate in (('baseline',baseline),('candidate',rtl)):
    d=here/variant; d.mkdir(exist_ok=True)
    (d/'rom.hex').write_text((here/'rom.hex').read_text())
    # A native RF with zeroBoot uses a separate SpinalHDL memory image.
    rf_image = candidate.with_name('MuraxJtag.v_toplevel_system_cpu_RegFilePlugin_regFile.bin')
    zero_boot = rf_image.name in candidate.read_text()
    if zero_boot:
        if rf_image.read_text().splitlines() != ['0' * 32] * 32:
            raise RuntimeError(f'Invalid register file initialization in {rf_image}')
        shutil.copy2(rf_image, d)
    if by_retire:
        design=candidate
        tb_path=root/'tests/bypass_retire_tb.v'
    else:
        design=baseline
        tb_path=d/'check.v'
        s=candidate.read_text()
        core=s[s.index('module VexRiscv '):s.index('module BufferCC_2 (')].replace('module VexRiscv ','module Candidate ').replace('parameter HELD_IRAM = 0','parameter HELD_IRAM = 1')
        (d/'check.v').write_text(core+tb)
    flags=['-DAREA_TRAP'] if trap else []
    if 'AreaRegFile_src' in design.read_text():
        flags+=['-DRF_FALL_WRITE']
    if 'ALU54D' in design.read_text() or 'MULT36X36' in design.read_text():
        flags+=['-DAREA_DSP_REG']
    if zero_boot and by_retire:
        flags+=['-DRF_ZERO_BOOT']
    if native:
        flags+=['-DCOMPARE_CYCLES']
        if variant=='candidate' or os.environ.get('BYPASS_NATIVE_BASELINE')=='1':
            flags+=['-DNATIVE_AREA','-DSYNTHESIS']
    call([suite/'bin/iverilog.exe','-g2012',*flags,'-s','check','-o','check.vvp',design,ide/'simlib/gw1n/prim_sim.v',tb_path],d,'compile.log')
    call([suite/'bin/vvp.exe','check.vvp'],d,'run.log')
    log=(d/'run.log').read_text()
    assert 'PASS clocks=' in log
    print(variant,next(line for line in log.splitlines() if 'PASS clocks=' in line),flush=True)
    if by_retire:
        streams.append([line for line in log.splitlines() if line.startswith(('RET ','STORE '))])
    if native:
        timing.append([line for line in log.splitlines() if line.startswith(('CYCLE ','PASS clocks=','WB hits '))])
if by_retire:
    if streams[0]!=streams[1] or not streams[0]:
        raise RuntimeError('Retirement, register writeback or store stream changed')
    print('PASS matching retirement and store events:',len(streams[0]))
if native:
    if os.environ.get('BYPASS_ALLOW_TIMING_CHANGE') != '1' and (timing[0]!=timing[1] or len(timing[0])!=len(streams[0])+2):
        raise RuntimeError('Event cycles, bus stalls or WB coverage changed')
    if os.environ.get('BYPASS_ALLOW_TIMING_CHANGE') == '1':
        print('PASS matching architectural events with changed prediction timing')
    else:
        print('PASS matching event cycles, bus stalls and WB coverage')
