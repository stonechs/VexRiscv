`timescale 1ns/1ps
module coremark_v25_tb;
  reg clk=0, rst=1, hold=1, cyc=0;
  reg [31:0] adr=0, dat=0;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  wire [39:0] mailbox;
  reg [7:0] i0[0:2047], i1[0:2047], i2[0:2047], i3[0:2047];
  integer i;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(1'b1),
    .io_loaderAdr(adr), .io_loaderDat(dat), .io_loaderSel(4'hf),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0), .io_debugMailbox(mailbox));
  initial begin
    // Let the generated RAM's own initialization complete before replacing it.
    #1;
    $readmemh("i0.hex", i0); $readmemh("i1.hex", i1);
    $readmemh("i2.hex", i2); $readmemh("i3.hex", i3);
    for (i=0; i<2048; i=i+1) dut.system_instructionRam.ram[i] = {i3[i],i2[i],i1[i],i0[i]};
    $readmemh("d0.hex", d0); $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2); $readmemh("d3.hex", d3);
    for(i=0; i<1024; i=i+1) begin
      @(negedge clk); cyc=1; adr=32'h2000+4*i; dat={d3[i],d2[i],d1[i],d0[i]};
    end
    @(negedge clk); cyc=0; hold=0;
    repeat(5) @(negedge clk); rst=0;
    wait(mailbox[39:32] != 0);
    if(mailbox[31:30] !== 2'b10 || mailbox[29:0] == 0)
      $fatal(1, "Benchmark selfcheck failed: %h", mailbox);
    $display("PASS benchmark cycles=%0d", mailbox[29:0]);
    $finish;
  end
  initial begin #2000000000; $fatal(1, "Benchmark timeout"); end
  // Opt in with +WAVEFORM. Keep normal regressions free of trace I/O.
  initial if ($test$plusargs("WAVEFORM")) begin
    $dumpfile("coremark.vcd");
    $dumpvars(1, coremark_v25_tb);
    $dumpvars(1, dut.system_cpu);
  end
endmodule
