`timescale 1ns/1ps
// Inject only at Decode. Check side effects and the complete held EX bundle.
module early_decode_tb;
  GSR GSR(1'b1);
  reg clk = 0, stall = 0;
  reg [31:0] insn;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0),
               .resetCtrl_mainClkReset(1'b0));
  wire [3:0] effects = {dut.execute_REGFILE_WRITE_VALID,
                        dut.execute_MEMORY_ENABLE, dut.execute_BRANCH_CTRL};
  wire [50:0] bundle = {dut.execute_INSTRUCTION, effects, dut.execute_SRC1_CTRL,
      dut.execute_SRC2_CTRL, dut.execute_SRC_LESS_UNSIGNED, dut.execute_SRC_USE_SUB_LESS,
      dut.execute_SRC2_FORCE_ZERO, dut.execute_ALU_CTRL, dut.execute_LOGIC_CODE,
      dut.execute_SHIFT_CTRL, dut.execute_IS_MUL, dut.execute_MEMORY_STORE};
  reg [50:0] held;
  integer n = 0;
`ifdef FAZY_RV32E
  localparam E = 1;
`else
  localparam E = 0;
`endif
  task tick;
    begin #2; clk = 1; #2; clk = 0; #2; end
  endtask
  task check(input [31:0] op, input [3:0] want, input high_tag);
    begin
      stall = 0;
      insn = op;
      tick();
      if (dut.execute_INSTRUCTION !== op || effects !== ((E && high_tag) ? 4'b0 : want))
        $fatal(1,"decode op=%h effects=%b expected=%b high=%b",op,effects,want,high_tag);
      held = bundle;
      stall = 1;
      insn = ~op;
      tick();
      if (bundle !== held) $fatal(1,"EX control changed while stalled op=%h",op);
      n = n + 1;
    end
  endtask
  initial begin
    force dut.decode_INSTRUCTION = insn;
    force dut.execute_arbitration_isStuck = stall;
    check(32'h002081b3, 4'b1000, 0); // ADD
    check(32'h00208133, 4'b1000, 0);
    check(32'h00208033, 4'b0000, 0); // x0
    check(32'h002089b3, 4'b1000, 1); // high rd
    check(32'h002881b3, 4'b1000, 1); // high rs1
    check(32'h012081b3, 4'b1000, 1); // high rs2
    check(32'h01f09193, 4'b1000, 0); // shamt 31
    check(32'hfff08193, 4'b1000, 0); // negative I
    check(32'hfffff1b7, 4'b1000, 0); // U
    check(32'hfff0a183, 4'b1100, 0); // LW
    check(32'h0000a003, 4'b0100, 0); // LW x0 still reads bus
    check(32'h0000a983, 4'b1100, 1);
    check(32'h0020a823, 4'b0100, 0); // S immediate bit 4
    check(32'h0120a023, 4'b0100, 1);
    check(32'h00208863, 4'b0001, 0); // B offset bit 4
    check(32'h01208063, 4'b0001, 1);
    check(32'hfffff1ef, 4'b1010, 0); // J
    check(32'h000881e7, 4'b1011, 1); // JALR
    check(32'hfff081e7, 4'b1011, 0);
    check(32'h300fd1f3, 4'b0000, 0); // CSR disabled
    check(32'h0000000f, 4'b0000, 0); // FENCE
    $display("PASS decode and hold checks=%0d rv32e=%0d", n, E);
    $finish;
  end
endmodule
