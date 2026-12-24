`timescale 1ns/1ps
module timer_readonly_tb;
`ifdef AREA_DSP_REG
  GSR GSR(.GSRI(1'b1));
`endif
  reg clk=0, rst=1, sel=0, en=0, wr=0;
  reg [4:0] addr=0;
  reg [31:0] data=0;
  wire [31:0] oldRead, newRead, oldCount, newCount;
  wire oldIrq, newIrq, oldReady, newReady, oldError, newError;
  reg checking=0;
  reg [31:0] randomState=32'h8c729a31;
  integer i;
  always #5 clk=~clk;
  MuraxCompactTimerBaseline baseline(
    .io_apb_PADDR(addr), .io_apb_PSEL(sel), .io_apb_PENABLE(en),
    .io_apb_PWRITE(wr), .io_apb_PWDATA(data), .io_apb_PRDATA(oldRead),
    .io_apb_PREADY(oldReady), .io_apb_PSLVERROR(oldError),
    .io_interrupt(oldIrq), .io_cycleCount(oldCount),
    .io_mainClk(clk), .resetCtrl_systemReset(rst));
  MuraxCompactTimer candidate(
    .io_apb_PADDR(addr), .io_apb_PSEL(sel), .io_apb_PENABLE(en),
    .io_apb_PWRITE(wr), .io_apb_PWDATA(data), .io_apb_PRDATA(newRead),
    .io_apb_PREADY(newReady), .io_apb_PSLVERROR(newError),
    .io_interrupt(newIrq), .io_cycleCount(newCount),
    .io_mainClk(clk), .resetCtrl_systemReset(rst));
  always @(posedge clk) begin
    #1;
    if (checking) begin
      if ((^oldCount === 1'bx) || oldCount !== newCount || oldIrq !== newIrq ||
          oldReady !== newReady || oldError !== newError)
        $fatal(1,"timer behavior mismatch count=%h/%h irq=%b/%b",oldCount,newCount,oldIrq,newIrq);
      if (addr == 5'h14 || addr == 5'h18) begin
        if (oldRead !== newRead) $fatal(1,"count read mismatch addr=%h",addr);
      end else if (newRead !== 0) $fatal(1,"restricted read addr=%h data=%h",addr,newRead);
    end
  end
  task writeReg(input [4:0] a, input [31:0] d);
    begin
      @(negedge clk); sel=1; en=0; wr=1; addr=a; data=d;
      @(negedge clk); en=1;
      @(negedge clk); sel=0; en=0; wr=0;
    end
  endtask
  initial begin
    repeat (4) @(negedge clk);
    rst=0;
    writeReg(5'h00,2); // Short prescaler exercises upper counter ticks.
    writeReg(5'h10,3); // Clear and set upper limit.
    writeReg(5'h0c,0);
    writeReg(5'h08,1);
    checking=1;
    writeReg(5'h0c,32'h10002);
    repeat (30) @(negedge clk);
    if (!newIrq) $fatal(1,"timer interrupt did not assert");
    writeReg(5'h0c,0);
    writeReg(5'h04,1);
    repeat (3) @(negedge clk);
    if (newIrq) $fatal(1,"timer interrupt did not clear");
    // Check a full prescaler period with the actual benchmark settings.
    writeReg(5'h10,16'hffff);
    writeReg(5'h00,16'hffff);
    writeReg(5'h0c,32'h10002);
    addr=5'h18;
    repeat (65536) @(negedge clk);
    if (newCount[31:16] !== 16'd1) $fatal(1,"missing carry into upper counter");
    for (i=0;i<5000;i=i+1) begin
      @(negedge clk);
      randomState={randomState[30:0],randomState[31]^randomState[21]^randomState[1]^randomState[0]};
      addr={randomState[4:2],2'b00};
      sel=1; en=1; wr=randomState[5];
      data={16'd0,randomState[15:0]};
      if (addr==5'h00) data={16'd0,12'd0,randomState[9:6]};
      if (addr==5'h0c) data={15'd0,randomState[6],14'd0,randomState[8:7]};
    end
    @(negedge clk); sel=0; en=0; wr=0;
    $display("PASS timer count, writes, interrupt and restricted reads");
    $finish;
  end
endmodule
