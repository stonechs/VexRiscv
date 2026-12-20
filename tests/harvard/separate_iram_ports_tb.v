`timescale 1ns/1ps
module separate_iram_ports_tb;
  reg clk=0, rst=1, hold=1, cyc=0, we=0;
  reg [31:0] addr=0, data=0, pc=0;
  reg [3:0] mask=0;
  always #10 clk=~clk;
  wire [31:0] readback;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(we),
    .io_loaderAdr(addr), .io_loaderDat(data), .io_loaderSel(mask), .io_loaderRdt(readback),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(32'd0));
  task write_word(input [31:0] a, input [31:0] d, input [3:0] m);
    begin
      @(negedge clk); addr=a; data=d; mask=m; cyc=1; we=1;
      @(posedge clk); #1;
      @(negedge clk); cyc=0; we=0;
    end
  endtask
  task read_word(input [31:0] a, input [31:0] expected);
    begin
      @(negedge clk); addr=a; cyc=1; we=0;
      @(posedge clk); #1;
      if (readback !== expected) $fatal(1,"loader read %h got %h expected %h",a,readback,expected);
      @(negedge clk); cyc=0;
    end
  endtask
  task fetch_word(input [31:0] a, input [31:0] expected);
    begin
      @(negedge clk); pc=a;
      @(posedge clk); #1;
      if (dut.system_cpu_iBus_rsp_payload_inst !== expected)
        $fatal(1,"CPU fetch %h got %h expected %h",a,dut.system_cpu_iBus_rsp_payload_inst,expected);
    end
  endtask
  initial begin
    repeat(3) @(negedge clk);
    write_word(32'h100,32'h12345678,4'hf);
    write_word(32'h104,32'h89abcdef,4'hf);
    write_word(32'h100,32'h00aa00bb,4'b0101);
    read_word(32'h100,32'h12aa56bb);
    read_word(32'h104,32'h89abcdef);
    @(negedge clk); hold=0; rst=0;
    repeat(100) @(negedge clk);
    force dut.system_cpu_iBus_cmd_payload_pc=pc;
    force dut.system_fetchRamEnable=1'b1;
    fetch_word(32'h80000100,32'h12aa56bb);
    fetch_word(32'h80000104,32'h89abcdef);
    release dut.system_fetchRamEnable;
    release dut.system_cpu_iBus_cmd_payload_pc;
    $display("PASS separate_iram_ports_tb loader writes, byte masks, readback and CPU fetch");
    $finish;
  end
endmodule
