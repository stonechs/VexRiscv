`timescale 1ns/1ps
module benchmark_ram_tb;
`ifdef AREA_DSP_REG
  GSR GSR(.GSRI(1'b1));
`endif
  reg clk=0, rst=1, hold=1, cyc=0, we=1, done=0;
  reg [31:0] adr=0, dat=0;
  wire [31:0] rdt;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  reg [7:0] i0[0:2047], i1[0:2047], i2[0:2047], i3[0:2047];
  reg [31:0] status, cycles, detail;
  integer i;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(we),
    .io_loaderAdr(adr), .io_loaderDat(dat), .io_loaderSel(4'hf),
    .io_loaderRdt(rdt), .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0),
    .io_jtag_tck(1'b0), .io_gpioA_read(32'd0), .io_debugMailbox());

  // Observe the CPU's final status store to decide when to emulate host hold.
  always @(posedge clk)
    if (!rst && !hold && dut.system_ramBus_cmd_valid &&
        dut.system_ramBus_cmd_payload_write &&
        dut.system_ramBus_cmd_payload_address == 32'h2000 &&
        (|dut.system_ramBus_cmd_payload_data[31:30]))
      done <= 1;

  task read_word(input [31:0] address, output [31:0] value);
    begin
      @(negedge clk); adr=address; cyc=1; we=0;
      repeat (3) @(negedge clk);
      value=rdt;
      cyc=0;
    end
  endtask

  initial begin
    #1;
    $readmemh("i0.hex", i0); $readmemh("i1.hex", i1);
    $readmemh("i2.hex", i2); $readmemh("i3.hex", i3);
    for (i=0; i<2048; i=i+1)
      dut.system_instructionRam.ram[i] = {i3[i],i2[i],i1[i],i0[i]};
    $readmemh("d0.hex", d0); $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2); $readmemh("d3.hex", d3);
    for (i=0; i<1024; i=i+1) begin
      @(negedge clk); cyc=1; adr=32'h2000+4*i; dat={d3[i],d2[i],d1[i],d0[i]};
    end
    @(negedge clk); cyc=0; hold=0;
    repeat (5) @(negedge clk); rst=0;
    wait(done);
    repeat (5) @(negedge clk);
    hold=1; rst=1;
    read_word(32'h2000, status);
    read_word(32'h2004, cycles);
    read_word(32'h2008, detail);
    if ($test$plusargs("DIRECTED")) begin
      if (status !== 32'h80000001)
        $fatal(1, "Directed result failed: status=%h", status);
      $display("PASS benchmark cycles=1");
    end else begin
      if (status !== 32'h80000000 || cycles === 0 || detail !== 0)
        $fatal(1, "RAM result failed: status=%h cycles=%h detail=%h", status, cycles, detail);
      $display("PASS benchmark cycles=%0d", cycles);
    end
    $finish;
  end
  initial begin #2000000000; $fatal(1, "Benchmark timeout"); end
endmodule
