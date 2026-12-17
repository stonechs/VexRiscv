`timescale 1ns/1ps
module jalr_target_tb;
  reg clk = 0;
  reg [31:0] rs1, instruction, expected;
  integer i;
  always #10 clk = ~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(1'b1),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0)
  );
  initial begin
    for (i = 0; i < 1000; i = i + 1) begin
      rs1 = $random;
      instruction = $random;
      if (i == 0) begin rs1 = 32'hffffffff; instruction = 32'h00100067; end
      if (i == 1) begin rs1 = 32'h00000001; instruction = 32'hfff00067; end
      force dut.system_cpu.execute_RS1 = rs1;
      force dut.system_cpu.execute_INSTRUCTION = instruction;
      expected = rs1 + {{20{instruction[31]}}, instruction[31:20]};
      #1;
      if (dut.system_cpu.execute_TargetStaticBranchPlugin_jalrTarget !== expected)
        $fatal(1, "JALR target mismatch rs1=%h instruction=%h got=%h expected=%h",
          rs1, instruction, dut.system_cpu.execute_TargetStaticBranchPlugin_jalrTarget, expected);
      release dut.system_cpu.execute_RS1;
      release dut.system_cpu.execute_INSTRUCTION;
    end
    $display("PASS 1000 JALR target additions");
    $finish;
  end
endmodule
