// Post-route functional PC path. Drive stage inputs, not the address result.
// Probe the actual address pins of all 4 instruction SPs.
`timescale 1ns/1ps
module routed_pc;
 reg [31:0] op,imm,base,ep,dp;
 reg hold,inc,redirect;
 reg [11:0] adr;
 wire [1:0] state={1'b0,hold};
 wire [3:0] code={op[6],op[4],op[2],op[5]^op[3]};
 wire [1:0] opSize=op[13:12];
 wire [24:0] body=op[31:7];
 wire [10:0] ex=ep[12:2],dec=dp[12:2];
 integer seed=521,k,n=0;
 murax_tangnano4k_jtag dut(.clk27M(1'b0),.reset_n(1'b1),.tck_pad_i(1'b0),.tms_pad_i(1'b0),.tdi_pad_i(1'b0));
 wire [10:0] a0=dut.\murax/system_instructionRam/ram_ram_0 .AD[13:3];
 wire [10:0] a1=dut.\murax/system_instructionRam/ram_ram_1 .AD[13:3];
 wire [10:0] a2=dut.\murax/system_instructionRam/ram_ram_2 .AD[13:3];
 wire [10:0] a3=dut.\murax/system_instructionRam/ram_ram_3 .AD[13:3];
 task sample(input [31:0] want);
 begin
  #5;
  if({a0,a1,a2,a3}!=={4{want[12:2]}})
    $fatal(1,"n=%d hold=%b redirect=%b op=%h base=%h ep=%h dp=%h addr %h want %h",n,hold,redirect,op,base,ep,dp,{a0,2'b0},want&32'h1ffc);
  n=n+1;
 end endtask
 task test(input [31:0] ins, input [31:0] target);
 begin
  op=ins;inc=k[0];hold=0;redirect=1;sample(target);
  hold=1;sample({adr,2'b00});
  redirect=0;sample({adr,2'b00});
  hold=0;sample(dp+(inc?4:0));
 end endtask
 initial begin
  force dut.\murax/system_cpu_dBus_cmd_payload_size =opSize;
  force dut.loader_status=state;
  force dut.loader_adr=adr;
  force dut.\murax/system_cpu/AreaFetch_fetchPc_pcReg =dec;
  force dut.\murax/system_cpu/AreaFetch_fetchPc_inc =inc;
  force dut.\murax/system_cpu/decode_to_execute_PC =ex;
  force dut.\murax/AreaPipeline_saved =code;
  force dut.\murax/system_cpu/AreaPipeline_saved_0 =body;
  force dut.\murax/system_cpu/RegFilePlugin_regFile_RegFilePlugin_regFile_0_0_s0 .DO=base;
`ifdef FAZY_5022
  // Make BEQ true. Leave redirect, JALR carry and the PC sum unforced.
  force dut.\murax/system_cpu/RegFilePlugin_regFile_spinal_port0 =base;
  force dut.\murax/AreaPipeline_saved_28_8 =1'b0;
  force dut.\murax/memory_arbitration_isValid_7 =1'b1;
  force dut.\murax/execute_arbitration_isValid =redirect;
`else
  force dut.\murax/system_cpu/addSubBit_I0_5 =1'b0;
  force dut.\murax/n1600_5 =1'b0;
  force dut.\murax/memory_arbitration_isValid_7 =1'b1;
  force dut.\murax/execute_arbitration_isValid =redirect;
`endif
  for(k=0;k<4096;k=k+1)begin
   adr=k&2047;dp=$random(seed)&32'h1ffc;ep=$random(seed)&32'h1ffc;base=$random(seed);
   imm={{20{k[11]}},k[11:0]};
   test({imm[11:0],5'd2,3'd0,5'd1,7'h67},base+imm);
   imm={{19{k[11]}},k[11:0],1'b0};
   test({imm[12],imm[10:5],13'b0,imm[4:1],imm[11],7'h63},ep+imm);
   imm=$random(seed);imm={{11{imm[20]}},imm[20:1],1'b0};
   test({imm[20],imm[10:1],imm[11],imm[19:12],5'd1,7'h6f},ep+imm);
  end
  $display("PASS post-route IRAM PC checks=%d",n);$finish;
 end
endmodule
