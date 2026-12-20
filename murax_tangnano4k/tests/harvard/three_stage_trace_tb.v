`timescale 1ns/1ps
module trace_tb;
reg clk=0,rst=1;
integer c=0;
always #10 clk=~clk;
MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(1'b0),.io_loaderCyc(1'b0),
.io_loaderWe(1'b0),.io_loaderAdr(32'd0),.io_loaderDat(32'd0),.io_loaderSel(4'd0),
.io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(32'd0));
task put_word(input integer a,input [31:0] w);
begin
dut.system_ram.ram_symbol0[a]=w[7:0]; dut.system_ram.ram_symbol1[a]=w[15:8];
dut.system_ram.ram_symbol2[a]=w[23:16]; dut.system_ram.ram_symbol3[a]=w[31:24];
`ifdef HARVARD
dut.system_instructionRam.ram_symbol0[a]=w[7:0]; dut.system_instructionRam.ram_symbol1[a]=w[15:8];
dut.system_instructionRam.ram_symbol2[a]=w[23:16]; dut.system_instructionRam.ram_symbol3[a]=w[31:24];
`endif
end
endtask
initial begin
#1;
put_word(0,32'h00000097);
put_word(1,32'h0400a103);
put_word(2,32'h002101b3);
put_word(3,32'h0440a203);
put_word(4,32'h0480a283);
put_word(5,32'h00520333);
put_word(6,32'h0000006f);
put_word(16,21);put_word(17,33);put_word(18,44);
repeat(5) @(negedge clk);rst=0;
repeat(110) @(negedge clk);
if(dut.system_cpu.RegFilePlugin_regFile[3] !== 42 || dut.system_cpu.RegFilePlugin_regFile[6] !== 77) $fatal(1,"bad results");
$finish;
end
always @(posedge clk) if(!rst) begin
  c=c+1;
  if(c>=65 && c<=100)
    $display("C%0d EX=%b/%b:%08h:%08h MEM=%b/%b:%08h:%08h IF=%b/%b D=%b/%b rsp=%b WB=%b:x%0d=%0d", c,
      dut.system_cpu.execute_arbitration_isValid, dut.system_cpu.execute_arbitration_isFiring,
      dut.system_cpu.execute_PC, dut.system_cpu.execute_INSTRUCTION,
      dut.system_cpu.memory_arbitration_isValid, dut.system_cpu.memory_arbitration_isFiring,
      dut.system_cpu.memory_PC, dut.system_cpu.memory_INSTRUCTION,
      dut.system_cpu.iBus_cmd_valid, dut.system_cpu.iBus_cmd_ready,
      dut.system_cpu.dBus_cmd_valid, dut.system_cpu.dBus_cmd_ready,
      dut.system_cpu.dBus_rsp_ready, dut.system_cpu.lastStageRegFileWrite_valid,
      dut.system_cpu.lastStageRegFileWrite_payload_address,
      dut.system_cpu.lastStageRegFileWrite_payload_data);
end
endmodule
