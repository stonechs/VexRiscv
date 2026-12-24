"""Attach the generated SpinalHDL EX unit to the frozen V4.8.18 host."""
import hashlib, re, sys
from pathlib import Path
here = Path(__file__).resolve().parent
base = here.parents[1]/'src/v4818'
soc = Path(sys.argv[1]).resolve()
rtl = base/'MuraxJtag.v'
assert hashlib.sha256(rtl.read_text().encode()).hexdigest()=='864fc2d07a0f23738641b2f9e697ac455467395a41bc01781e4d00c4a7c31cc5'
unit=(soc/'generated'/'ExMulShift.v').read_text()
# Spinal adds this optional header only when invoked inside a Git checkout.
unit=re.sub(r'^// Git hash  : [0-9a-f]+\n', '', unit, flags=re.M)
s=rtl.read_text()
def splice(start, end, value):
    global s
    assert s.count(start)==1, start
    a=s.index(start)
    b=s.index(end,a)
    s=s[:a]+value+s[b:]
def replace(old,new):
    global s
    assert s.count(old)==1,old
    s=s.replace(old,new)

splice('  always @(*) begin\n    _zz_lastStageRegFileWrite_payload_data = memory_REGFILE_WRITE_DATA;', '  // A memory operation', '''  // Ordinary, DSP and formatted Load data share one forwarding/writeback bus.
  // The reset write initializes x0 and must not use the EX payload.
  always @(*) begin
    _zz_lastStageRegFileWrite_payload_data = _zz_10 ? 32'd0 : _zz_execute_RS1_2;
  end

''')
splice('  assign execute_MuraxMulPlugin_operandA =', '  assign when_DebugPlugin_l238', '''  // Compute in EX after both bypass muxes. Hold data and readiness together
  // on MEM backpressure. The Load path still checks its response in MEM.
  wire [31:0] ex_final_data;
  wire ex_forward_ready;
  ExMulShift ex_mul_shift (
    .rs1(execute_RS1), .factorOrRs2(_zz_execute_MuraxMulPlugin_operandB),
    .op(execute_INSTRUCTION[13:12]), .amount(execute_SRC2[4:0]),
    .mul(execute_IS_MUL), .shift(execute_SHARED_SHIFT),
    .left(execute_SHIFT_CTRL == ShiftCtrlEnum_SLL_1),
    .arithmetic(execute_SHIFT_CTRL == ShiftCtrlEnum_SRA_1),
    .ordinary(_zz_execute_to_memory_REGFILE_WRITE_DATA),
    .ordinaryReady(execute_BYPASSABLE_MEMORY_STAGE || ex_load_op),
    .writeData(ex_final_data), .readyInMem(ex_forward_ready)
  );
''')
splice('      // OR the one-hot inputs into the encoded class', '    end\n    if(when_Pipeline_l124_34)', '''      // DSP data now uses the same MEM class as integer results.
      mem_class <= ({2{execute_MEMORY_ENABLE}} & MEM_BUS) |
                   ({2{execute_ENV_CTRL == EnvCtrlEnum_XRET}} & MEM_RET);
      mem_subtype <= execute_MEMORY_ENABLE ? execute_MEMORY_STORE :
                     (&execute_INSTRUCTION[29:28]);
''')
splice('    if(when_Pipeline_l124_39) begin','    if(execute_CsrPlugin_csr_836) begin','')
replace('MEM_DSP=2\'b10, ','')
replace('execute_to_memory_BYPASSABLE_MEMORY_STAGE <= execute_BYPASSABLE_MEMORY_STAGE || ex_load_op;', 'execute_to_memory_BYPASSABLE_MEMORY_STAGE <= ex_forward_ready;')
for bits in ['31:2','1:0']:
    replace('_zz_execute_to_memory_REGFILE_WRITE_DATA['+bits+']','ex_final_data['+bits+']')
obsolete=r'\b(?:_zz__zz_memory_MUL_HIGH|_zz_memory_MUL_HIGH|memory_(?:MUL_\w+|SHIFT_\w+|IS_MUL|GroupedMemoryWritebackPlugin_\w+)|execute_to_memory_MUL_[AB]|execute_MUL_(?:A|B|LOW_SELECT)|execute_MuraxMulPlugin_\w+|_zz_lastStageRegFileWrite_payload_data_1|when_Pipeline_l124_(?:39|40)|when_DBusSimplePlugin_l571)\b'
s=re.sub(r'^  (?:wire|reg|assign) +[^\n]*?'+obsolete+r'[^\n]*\n','',s,flags=re.M)
assert not re.search(obsolete,s)
for a,b in [('_zz_execute_MUL_LOW_SELECT_2','ex_shift_amount'),('_zz_execute_MUL_LOW_SELECT_1','ex_shift_left'),('_zz_execute_MUL_LOW_SELECT','ex_shift_active'),('_zz_execute_MuraxMulPlugin_operandB_1','ex_right_factor_index'),('_zz_execute_MuraxMulPlugin_operandB','ex_factor_or_rs2')]:
    s=s.replace(a,b)
replace('  // The saved class includes exact loads. Only memory operations need a','  // Integer, shift and multiply results are ready. Only loads need a')
assert 'module ExMulShift' in unit and 'posedge' not in unit
(soc/'MuraxJtag.v').write_text(s+'\n'+unit,newline='\n')
print('Generated',soc/'MuraxJtag.v')

if (soc/'MuraxJtag.v').read_text() != (here.parents[1]/'src/v4819/MuraxJtag.v').read_text():
    raise SystemExit('Regenerated RTL differs from release. Inspect before updating.')
print('PASS regenerated V4.8.19 RTL matches release')
