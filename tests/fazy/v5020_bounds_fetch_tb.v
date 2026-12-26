// PC width 14 exposes the first word just outside the 8 KiB IRAM.
// Force accepted fetches, then observe the response at the CPU port.
`timescale 1ns/1ps
module bounds_fetch_tb #(parameter CHECKED=0);
  GSR GSR(.GSRI(1'b1));
  reg clk=0, rst=1;
  reg [31:0] pc=0;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),
    .io_loaderHold(1'b0),.io_loaderCyc(1'b0),.io_loaderWe(1'b0),
    .io_loaderAdr(32'b0),.io_loaderDat(32'b0),.io_loaderSel(4'hf),
    .io_jtag_tck(1'b0),.io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_gpioA_read(1'b0));
  always #10 clk=~clk;
  task fetch(input [31:0] address, input bad);
    begin
      @(negedge clk); pc=address;
      @(posedge clk); #2;
      if(!dut.system_cpu.iBus_rsp_valid || dut.system_cpu.iBus_rsp_payload_error!==bad ||
         dut.system_cpu.iBus_rsp_payload_inst!==(bad ? 32'd0 : 32'hf00002b7))
        $fatal(1,"fetch %h error=%b inst=%h",pc,dut.system_cpu.iBus_rsp_payload_error,
               dut.system_cpu.iBus_rsp_payload_inst);
    end
  endtask
  initial begin
    force dut.system_cpu_iBus_cmd_valid=1;
    force dut.system_cpu_iBus_cmd_payload_pc=pc;
    repeat(6) @(negedge clk); rst=0;
    repeat(80) @(negedge clk);
    fetch(0,0); fetch('h2000,CHECKED); fetch(0,0);
    $display("PASS PC14 BoundsCheck=%0d",CHECKED);
    $finish;
  end
endmodule
