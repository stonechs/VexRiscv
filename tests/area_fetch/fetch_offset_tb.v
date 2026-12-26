`timescale 1ns/1ps
module fetch_offset_tb;
  parameter integer PC_WIDTH = 13;
  localparam [31:0] MASK = (32'hffff_ffff >> (32-PC_WIDTH)) & 32'hffff_fffc;
  reg [31:0] insn, dec_pc, ex_pc, rs1, disp, expect_pc;
  reg redirect;
  integer k, n, seed;
`ifdef FAZY_RF_PORTS
  GSR GSR(1'b1);
`endif
  VexRiscv dut();

  // Exercise the real decoders and both adders. Only force the final choice
  // so each instruction tests its prediction and correction independently.
  task check(input [31:0] op, input [31:0] imm, input pred, input indirect);
    begin
      insn = op;
      redirect = 0;
`ifdef FAZY_RF_PORTS
      pred = 0; // No static prediction in fazy.
`endif
      expect_pc = (dec_pc + (pred ? imm : 4)) & MASK;
      #1;
      if (dut.AreaFetch_sum !== expect_pc[PC_WIDTH-1:0])
        $fatal(1,"prediction op=%h pc=%h got=%h want=%h",op,dec_pc,dut.AreaFetch_sum,expect_pc);
      redirect = 1;
      expect_pc = ((indirect ? rs1 : ex_pc) + (pred ? 4 : imm)) & MASK;
      #1;
      if (dut.AreaFetch_sum !== expect_pc[PC_WIDTH-1:0])
        $fatal(1,"correction op=%h pc=%h rs1=%h got=%h want=%h",op,ex_pc,rs1,dut.AreaFetch_sum,expect_pc);
      n = n + 2;
    end
  endtask

  initial begin
    force dut.decode_INSTRUCTION = insn;
    force dut.execute_INSTRUCTION = insn;
    force dut.decode_PC = dec_pc;
    force dut.execute_PC = ex_pc;
`ifdef FAZY_RF_PORTS
    force dut.execute_RS2 = rs1; // JALR reads its base on the second port.
`else
    force dut.execute_RS1 = rs1;
`endif
    force dut.decode_arbitration_isValid = 1'b1;
    force dut.AreaFetch_fetchPc_inc = 1'b1;
    force dut.AreaBranch_jumpInterface_valid = redirect;
    n = 0; seed = 4842;
    for (k=0; k<4096; k=k+1) begin
      dec_pc = $random(seed) & MASK; ex_pc = $random(seed) & MASK;
      rs1 = $random(seed);
      // All signed B displacements and every signed 12-bit JALR immediate.
      disp = {{19{k[11]}},k[11:0],1'b0};
      check({disp[12],disp[10:5],13'b0,disp[4:1],disp[11],7'h63},disp,disp[12] && !disp[1],0);
      disp = {{20{k[11]}},k[11:0]};
      check({disp[11:0],5'd2,3'd0,5'd1,7'h67},disp,0,1);
      disp = $random(seed);
      disp = {{11{disp[20]}},disp[20:1],1'b0};
      check({disp[20],disp[10:1],disp[11],disp[19:12],5'd1,7'h6f},disp,!disp[1],0);
    end
    $display("PASS fetch offset checks=%0d",n);
    $finish;
  end
endmodule
