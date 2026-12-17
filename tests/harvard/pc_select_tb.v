`timescale 1ns/1ps
module pc_select_tb;
 reg clk=0, rst=1, inc=0;
 reg [2:0] valid; reg v0, v1, v2;
 reg [31:0] seq, csr, branch_pc, predict_pc, expected;
 integer i;
 MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(1'b0),
  .io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),.io_loaderDat(32'd0),
  .io_loaderSel(4'd0),.io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(32'd0));
 initial begin
  force dut.system_cpu.IBusSimplePlugin_fetchPc_pcReg=seq;
  force dut.system_cpu.IBusSimplePlugin_fetchPc_inc=inc;
  force dut.system_cpu.CsrPlugin_jumpInterface_valid=v2;
  force dut.system_cpu.TargetStaticBranchPlugin_jumpInterface_valid=v1;
  force dut.system_cpu.IBusSimplePlugin_predictionJumpInterface_valid=v0;
  force dut.system_cpu.CsrPlugin_jumpInterface_payload=csr;
  force dut.system_cpu.TargetStaticBranchPlugin_jumpInterface_payload=branch_pc;
  force dut.system_cpu.IBusSimplePlugin_predictionJumpInterface_payload=predict_pc;
  for(i=0;i<10000;i=i+1) begin
   valid=i[2:0]; v0=valid[0]; v1=valid[1]; v2=valid[2]; inc=i[3];
   seq=$random & 32'hfffffffc; csr=$random & 32'hfffffffc;
   branch_pc=$random & 32'hfffffffc; predict_pc=$random & 32'hfffffffc;
   if(valid[2]) expected=csr;
   else if(valid[1]) expected=branch_pc;
   else if(valid[0]) expected=predict_pc;
   else expected=seq+(inc ? 4 : 0);
   #1;
   if(dut.system_cpu.IBusSimplePlugin_fetchPc_pc !== expected)
    $fatal(1,"PC priority valid=%b got=%h expected=%h",valid,dut.system_cpu.IBusSimplePlugin_fetchPc_pc,expected);
  end
  $display("PASS PC priority: 10000 cases"); $finish;
 end
endmodule
