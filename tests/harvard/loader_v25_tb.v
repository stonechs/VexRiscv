`timescale 1ns/1ps
module loader_split_tb;
  reg clk=0, rst=1, hold=1, cyc=0, we=0;
  reg [31:0] adr=0, dat=0;
  reg [3:0] sel=4'hf;
  wire [31:0] rdt;
  integer mask, lane;
  reg [31:0] expected;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),
    .io_loaderHold(hold),.io_loaderCyc(cyc),.io_loaderWe(we),
    .io_loaderAdr(adr),.io_loaderDat(dat),.io_loaderSel(sel),.io_loaderRdt(rdt),
    .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0),.io_debugMailbox());
  task wr(input [31:0] a,input [31:0] v,input [3:0] m);
    begin
      @(negedge clk); adr=a;dat=v;sel=m;we=1;cyc=1;
      @(posedge clk); #1;
      @(negedge clk);cyc=0;we=0;
    end
  endtask
  task rd(input [31:0] a,input [31:0] expected);
    begin
      @(negedge clk);adr=a;we=0;cyc=1;
      @(posedge clk);#1;
      if(rdt !== expected) $fatal(1,"Read %h got %h expected %h",a,rdt,expected);
      @(negedge clk);cyc=0;
    end
  endtask
  initial begin
    wr(32'h00000ffc,32'h11223344,4'hf);
    wr(32'h00001ffc,32'h55667788,4'hf);
    wr(32'h00002000,32'h89abcdef,4'hf);
    wr(32'h00002ffc,32'h76543210,4'hf);
    rd(32'h00000ffc,32'h11223344);
    rd(32'h00001ffc,32'h55667788);
    rd(32'h00002000,32'h89abcdef);
    rd(32'h00002ffc,32'h76543210);
    // Exercise every combination of the four native byte enables.
    for (mask=0; mask<16; mask=mask+1) begin
      wr(32'h00002004,32'h12345678,4'hf);
      wr(32'h00002004,32'haabbccdd,mask[3:0]);
      expected=32'h12345678;
      for (lane=0; lane<4; lane=lane+1)
        if (mask[lane]) expected[lane*8 +: 8]=32'haabbccdd >> (lane*8);
      rd(32'h00002004,expected);
    end
    wr(32'h00002ffc,32'h00aa0000,4'b0100);
    rd(32'h00002ffc,32'h76aa3210);
    rd(32'h00000ffc,32'h11223344);
    rd(32'h00001ffc,32'h55667788);
    rd(32'h00002000,32'h89abcdef);
    $display("PASS split loader boundaries and byte enables");
    $finish;
  end
  initial begin #100000; $fatal(1,"timeout"); end
  // Opt in with +WAVEFORM. Keep normal regressions free of trace I/O.
  initial if ($test$plusargs("WAVEFORM")) begin
    $dumpfile("loader.vcd");
    $dumpvars(1, loader_split_tb);
    $dumpvars(1, dut.system_cpu);
  end
endmodule


