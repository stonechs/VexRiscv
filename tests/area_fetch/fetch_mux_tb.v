`timescale 1ns/1ps
module fetch_mux_tb;
  reg [12:0] next_pc;
  reg [31:0] corrected_pc;
  reg [31:0] delta=0, offset=0;
  reg redirect;
  integer i, j, checks=0;
  reg [12:0] expected;
  MuraxJtag dut(.io_mainClk(1'b0), .io_asyncReset(1'b1),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(1'b0));
  task check_mux(input [12:0] n, input [12:0] c, input r);
    begin
      next_pc=n; corrected_pc=c; redirect=r;
      expected=(r ? c+offset : n+delta) & 13'h1ffc;
      #1;
      if (dut.system_cpu.AreaFetch_sum !== expected)
        $fatal(1,"FAIL mux next=%h corrected=%h redirect=%b got=%h expected=%h",
          n,c,r,dut.system_cpu.AreaFetch_sum,expected);
      checks=checks+1;
    end
  endtask
  initial begin
    // Force the named adder inputs so the test also checks carry from
    // JALR bits 1:0 before word alignment, including 8 KiB wraparound.
    force dut.system_cpu.AreaFetch_predictedBase=next_pc;
    force dut.system_cpu.AreaFetch_delta=delta;
    force dut.system_cpu.AreaFetch_offset=offset;
    force dut.system_cpu.AreaFetch_targetBase=corrected_pc;
    force dut.system_cpu.AreaBranch_jumpInterface_valid=redirect;
    for(i=0;i<13;i=i+1) for(j=0;j<13;j=j+1) begin
      check_mux(13'b1<<i,13'b1<<j,0);
      check_mux(13'b1<<i,13'b1<<j,1);
      check_mux(~(13'b1<<i),~(13'b1<<j),0);
      check_mux(~(13'b1<<i),~(13'b1<<j),1);
    end
    offset=1; delta=4;
    check_mux(13'h1ffc,13'h1fff,0);
    check_mux(13'h1ffc,13'h1fff,1);
    check_mux(0,13'h003,1);
    for(i=0;i<10000;i=i+1) begin
      offset=$random; delta=$random;
      next_pc=$random; corrected_pc=$random;
      check_mux(next_pc,corrected_pc,0);
      check_mux(next_pc,corrected_pc,1);
    end
    $display("PASS fetch mux checks=%0d",checks); $finish;
  end
endmodule
