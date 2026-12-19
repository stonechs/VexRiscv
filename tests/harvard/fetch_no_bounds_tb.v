`timescale 1ns/1ps
module fetch_no_bounds_tb;
  reg clk = 0, rst = 1;
  reg [31:0] pc = 0;
  reg [31:0] first_word;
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
      @(posedge clk);
      #1;
      if (dut.system_instructionRspAddressValid !== (addr[1:0] == 0) ||
          dut.system_cpu_iBus_rsp_payload_error !== (addr[1:0] != 0))
        $fatal(1, "alignment pc=%h valid=%b", addr, dut.system_instructionRspAddressValid);
      if (addr[1:0] != 0 && dut.system_cpu_iBus_rsp_payload_inst !== 32'd0)
        $fatal(1, "unaligned instruction not masked");
    end
  endtask
  initial begin
    repeat (5) @(negedge clk);
    rst = 0;
    repeat (100) @(negedge clk);
    force dut.system_cpu_iBus_cmd_payload_pc = pc;
    force dut.system_fetchRamEnable = 1'b1;
    check_pc(32'h80000000);
    first_word = dut.system_cpu_iBus_rsp_payload_inst;
    if ((^first_word) === 1'bx) $fatal(1, "instruction RAM not initialized");
    check_pc(32'h80002000);
    if (dut.system_cpu_iBus_rsp_payload_inst !== first_word) $fatal(1, "range alias mismatch");
    check_pc(32'h00000000);
    if (dut.system_cpu_iBus_rsp_payload_inst !== first_word) $fatal(1, "high address alias mismatch");
    check_pc(32'h80000001);
    for (i = 0; i < 10000; i = i + 1) check_pc($random);
    release dut.system_fetchRamEnable;
    release dut.system_cpu_iBus_cmd_payload_pc;
    $display("PASS fetch_no_bounds_tb 10004 addresses");
    $finish;
  end
endmodule
