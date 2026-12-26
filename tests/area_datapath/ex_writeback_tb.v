`timescale 1ns/1ps
// Observe the shared MEM interface. The two implementations differ in
// whether execute_EX_RESULT itself is combinational or registered.
module ex_writeback_tb;
  GSR GSR(1'b1);
  reg clk = 0, stall = 0;
  reg [31:0] insn, a, b, held;
  reg signed [63:0] product;
  integer i, seed = 508, n = 0;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0),
               .resetCtrl_mainClkReset(1'b0));

  task check(input [31:0] op, input [31:0] expected, input freeze);
    begin
      stall = freeze;
      insn = op;
`ifdef FAZY_EARLY_DECODE
      // Clock Decode into EX without disturbing the previous MEM result.
      force dut.memory_arbitration_isStuck = 1'b1;
      #2; clk = 1; #2; clk = 0;
      force dut.memory_arbitration_isStuck = stall;
`endif
      #2;
      if (n != 0 && dut.memory_REGFILE_WRITE_DATA !== held)
        $fatal(1, "MEM changed before rising edge op=%h", op);
      clk = 1; #2;
      if (!freeze) held = expected;
      if (dut.memory_REGFILE_WRITE_DATA !== held || dut.AreaHazard_forward !== held)
        $fatal(1, "op=%h a=%h b=%h stall=%b got=%h expected=%h",
               op, a, b, freeze, dut.memory_REGFILE_WRITE_DATA, held);
      clk = 0; #2;
      n = n + 1;
    end
  endtask

  initial begin
`ifdef FAZY_EARLY_DECODE
    force dut.decode_INSTRUCTION = insn;
    force dut.execute_arbitration_isStuck = 1'b0;
`else
    force dut.execute_INSTRUCTION = insn;
`endif
    force dut.execute_RS1 = a;
    force dut.execute_RS2 = b;
    force dut.execute_arbitration_isValid = 1'b1;
    force dut.memory_arbitration_isStuck = stall;
    for (i = 0; i < 256; i = i + 1) begin
      a = $random(seed);
      b = $random(seed);
      b[4:0] = i[4:0];
      product = $signed(a) * $signed(b);
      check(32'h002081b3, a + b, 0);              // ADD
      check(32'h022091b3, product[63:32], 1);     // Hold ADD
      check(32'h022091b3, product[63:32], 0);     // MULH
      check(32'h0020c1b3, a ^ b, 1);              // Hold MULH
      check(32'h0020c1b3, a ^ b, 0);              // XOR
      check(32'h022081b3, product[31:0], 0);      // MUL
      check(32'h0020d1b3, a >> b[4:0], 0);        // SRL
      check(32'h002091b3, a << b[4:0], 0);        // SLL
      check(32'h4020d1b3, $signed(a) >>> b[4:0], 0); // SRA
      check(32'h0020a1b3, $signed(a) < $signed(b), 0); // SLT
    end
    $display("PASS EX/MEM writeback and stall checks=%0d", n);
    $finish;
  end
endmodule
