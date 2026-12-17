`timescale 1ns/1ps
module fetch_valid_tb;
  reg clk = 0, rst = 1;
  reg [31:0] pc = 0;
  reg expected;
  integer i;
  always #10 clk = ~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0)
  );
  task check_pc(input [31:0] addr);
    begin
      @(negedge clk);
      pc = addr;
      expected = addr >= 32'h80000000 && addr < 32'h80002000 && addr[1:0] == 0;
      @(posedge clk);
      #1;
      if (dut.system_instructionRspAddressValid !== expected ||
          dut.system_cpu_iBus_rsp_payload_error !== !expected)
        $fatal(1, "fetch validity pc=%h expected=%b got=%b", addr, expected, dut.system_instructionRspAddressValid);
    end
  endtask
  initial begin
    repeat (5) @(negedge clk);
    rst = 0;
    repeat (100) @(negedge clk);
    force dut.system_cpu_iBus_cmd_payload_pc = pc;
    check_pc(32'h7ffffffc);
    check_pc(32'h80000000);
    check_pc(32'h80000001);
    check_pc(32'h80001ffc);
    check_pc(32'h80001fff);
    check_pc(32'h80002000);
    check_pc(32'hffffffff);
    for (i = 0; i < 10000; i = i + 1) begin
      if (i & 1) check_pc(32'h80000000 | ($random & 32'h00003fff));
      else check_pc($random);
    end
    release dut.system_cpu_iBus_cmd_payload_pc;
    $display("PASS fetch_valid_tb 10007 addresses");
    $finish;
  end
endmodule
