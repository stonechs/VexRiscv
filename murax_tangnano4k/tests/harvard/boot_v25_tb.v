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
`ifdef VEX_VERIFY_SHORT_BOOT
    // The verification build supplies the short-delay program.
    $readmemh("boot-short/i0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("boot-short/i1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("boot-short/i2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("boot-short/i3.hex", dut.system_instructionRam.ram_symbol3);
`endif
    repeat(5) @(negedge clk); rst=0;
    wait(enable[0] === 1'b1);
    wait(gpio[0] === 1'b1);
`ifdef VEX_VERIFY_SHORT_BOOT
    $display("PASS V25 accelerated boot LED toggle cycles=%0d",cycles);
`else
    $display("PASS V25 boot LED toggle cycles=%0d",cycles);
`endif
    $finish;
  end
`ifdef VEX_VERIFY_SHORT_BOOT
  initial begin #5000000; $fatal(1,"boot timeout"); end
`else
  initial begin #150000000; $fatal(1,"boot timeout"); end
`endif
  // Opt in with +WAVEFORM. Keep normal regressions free of trace I/O.
  initial if ($test$plusargs("WAVEFORM")) begin
    $dumpfile("boot.vcd");
    $dumpvars(1, boot_v25_tb);
    $dumpvars(1, dut.system_cpu);
  end
endmodule
