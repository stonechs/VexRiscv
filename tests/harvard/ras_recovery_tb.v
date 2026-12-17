`timescale 1ns/1ps
module harvard_dhrystone_tb;
  reg clk = 0, rst = 1;
  wire [39:0] mailbox;
  integer wall_cycles = 0;
  always #10 clk = ~clk;
  always @(posedge clk) if (!rst) wall_cycles = wall_cycles + 1;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0), .io_debugMailbox(mailbox)
  );
`ifdef HARVARD
  integer simultaneous = 0;
  always @(posedge clk)
    if (!rst && dut.system_instructionRam.io_bus_cmd_valid && dut.system_ram.io_bus_cmd_valid)
      simultaneous = simultaneous + 1;
`endif
  integer injected = 0, recoveries = 0;
  always @(posedge clk) if (!rst && dut.system_cpu.execute_TargetStaticBranchPlugin_rasMismatch)
    recoveries = recoveries + 1;
  always @(negedge clk) begin
    if (!rst && !injected && dut.system_cpu.decode_VALID &&
        dut.system_cpu.decode_arbitration_isFiring &&
        dut.system_cpu.IBusSimplePlugin_predictionJumpInterface_valid) begin
      injected = 1;
      force dut.system_cpu.IBusSimplePlugin_predictionJumpInterface_payload = 32'h80000000;
`ifdef RAS_LIVE
      force dut.system_cpu.decode_STABLE = 1'b0;
`else
      force dut.system_cpu.decode_TARGET = 32'h80000000;
`endif
      @(posedge clk);
      #1;
      release dut.system_cpu.IBusSimplePlugin_predictionJumpInterface_payload;
`ifdef RAS_LIVE
      release dut.system_cpu.decode_STABLE;
`else
      release dut.system_cpu.decode_TARGET;
`endif
    end
  end
  initial begin
    #1;
    $readmemh("lane0.hex", dut.system_ram.ram_symbol0);
    $readmemh("lane1.hex", dut.system_ram.ram_symbol1);
    $readmemh("lane2.hex", dut.system_ram.ram_symbol2);
    $readmemh("lane3.hex", dut.system_ram.ram_symbol3);
`ifdef HARVARD
    $readmemh("lane0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("lane1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("lane2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("lane3.hex", dut.system_instructionRam.ram_symbol3);
`endif
    repeat (5) @(negedge clk);
    rst = 0;
    wait (mailbox[39:32] != 0);
    if (mailbox[31:30] !== 2'b10)
      $fatal(1, "Dhrystone failed: %h", mailbox);
    if (mailbox[29:0] == 0 || mailbox[29:0] > wall_cycles)
      $fatal(1, "Invalid benchmark cycle count: %0d (elapsed %0d)", mailbox[29:0], wall_cycles);
    $display("PASS Dhrystone cycles=%0d", mailbox[29:0]);
`ifdef HARVARD
    $display("Simultaneous instruction/data RAM requests=%0d", simultaneous);
`endif
    if (injected != 1 || recoveries == 0) $fatal(1, "No RAS recovery: injected=%0d recoveries=%0d", injected, recoveries);
    $display("PASS forced RAS target recovery: %0d", recoveries);
    $finish;
  end
  initial begin
    #10000000;
    $fatal(1, "Dhrystone timeout: %h", mailbox);
  end
endmodule
