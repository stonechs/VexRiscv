`timescale 1ns/1ps
module boot_v25_tb;
  reg clk=0, rst=1;
  wire [31:0] gpio, enable;
  integer cycles=0;
  always #10 clk=~clk;
  always @(posedge clk) cycles=cycles+1;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),
    .io_loaderHold(1'b0),.io_loaderCyc(1'b0),.io_loaderWe(1'b0),
    .io_loaderAdr(32'd0),.io_loaderDat(32'd0),.io_loaderSel(4'd0),
    .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0),.io_gpioA_write(gpio),.io_gpioA_writeEnable(enable));
  initial begin
    // Shorten only the boot delay constant in the simulation RAM.
    #1;
    if ({dut.system_instructionRam.ram_symbol3[5],
         dut.system_instructionRam.ram_symbol2[5],
         dut.system_instructionRam.ram_symbol1[5],
         dut.system_instructionRam.ram_symbol0[5]} !== 32'h00100e37)
      $fatal(1, "Unexpected boot delay instruction");
    dut.system_instructionRam.ram_symbol1[5] = 8'h1e;
    dut.system_instructionRam.ram_symbol2[5] = 8'h00;
    repeat(5) @(negedge clk); rst=0;
    wait(enable[0] === 1'b1);
    wait(gpio[0] === 1'b1);
    $display("PASS V25 accelerated boot LED toggle cycles=%0d",cycles);
    $finish;
  end
  initial begin #5000000; $fatal(1,"boot timeout"); end
endmodule
