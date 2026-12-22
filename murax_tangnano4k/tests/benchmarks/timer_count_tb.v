`timescale 1ns/1ps
module timer_count_tb;
  reg clk = 0;
  always #5 clk = ~clk;
  reg reset = 1;
  reg [4:0] addr = 0;
  reg sel = 0, en = 0, wr = 0;
  reg [31:0] wdata = 0;
  wire ready, error, irq;
  wire [31:0] rdata, count;
  reg [31:0] previous;
  integer i;

  MuraxCompactTimer dut (
    .io_apb_PADDR(addr), .io_apb_PSEL(sel), .io_apb_PENABLE(en),
    .io_apb_PREADY(ready), .io_apb_PWRITE(wr), .io_apb_PWDATA(wdata),
    .io_apb_PRDATA(rdata), .io_apb_PSLVERROR(error),
    .io_interrupt(irq), .io_cycleCount(count),
    .io_mainClk(clk), .resetCtrl_systemReset(reset)
  );

  task write_reg(input [4:0] a, input [31:0] d);
    begin
      @(negedge clk); addr = a; wdata = d; sel = 1; wr = 1; en = 0;
      @(negedge clk); en = 1;
      @(posedge clk); #1;
      if (!ready || error) $fatal(1, "APB write failed");
      @(negedge clk); sel = 0; en = 0; wr = 0;
    end
  endtask

  initial begin
    repeat (3) @(negedge clk);
    reset = 0;
    write_reg(5'h0c, 0);
    write_reg(5'h00, 32'hffff);
    write_reg(5'h10, 32'hffff);
    write_reg(5'h0c, 32'h10002);
    previous = count;
    for (i = 0; i < 140000; i = i + 1) begin
      @(posedge clk); #1;
      if (count !== previous + 32'd1)
        $fatal(1, "count discontinuity at %0d: %h -> %h", i, previous, count);
      previous = count;
    end
    @(negedge clk); addr = 5'h18; sel = 1; wr = 0; en = 1;
    #1;
    if (rdata !== count) $fatal(1, "APB count read mismatch");
    @(negedge clk); sel = 0; en = 0;
    // Normal timer operation and interrupt remain available after reconfiguration.
    write_reg(5'h0c, 0);
    write_reg(5'h04, 1);
    write_reg(5'h08, 1);
    write_reg(5'h00, 3);
    write_reg(5'h10, 4);
    write_reg(5'h0c, 32'h10002);
    repeat (25) @(negedge clk);
    if (!irq) $fatal(1, "timer interrupt missing");
    write_reg(5'h0c, 0);
    write_reg(5'h04, 1);
    repeat (2) @(negedge clk);
    if (irq) $fatal(1, "timer interrupt not cleared");
    $display("PASS timer count: 140000 cycles, timer interrupt and clear");
    $finish;
  end
endmodule
