`timescale 1ns/1ps
module upper_src_tb;
  parameter integer PC_WIDTH=13;
  localparam [31:0] PC_MASK = (32'hffff_ffff >> (32-PC_WIDTH)) & 32'hffff_fffc;
  reg [31:0] insn, pc, rf, bypass, rhs, imm, a;
  reg hit;
  integer k, n, seed;
`ifdef FAZY_DSP_REG
  GSR GSR(1'b1);
`endif
`ifdef FAZY_EARLY_DECODE
  reg clk=0;
  VexRiscv dut(.io_mainClk(clk));
`elsif FAZY_DSP_REG
  reg clk=0;
  VexRiscv dut(.io_mainClk(clk));
`else
  VexRiscv dut();
`endif

  task check(input [31:0] op, input [31:0] expected);
    begin
      insn = op;
      #1;
`ifdef FAZY_EARLY_DECODE
      clk=1; #1; clk=0; #1;
`endif
`ifdef FAZY_DSP_REG
      clk=1; #1; clk=0; #1;
`endif
      if (dut.execute_EX_RESULT !== expected || dut.execute_REGFILE_WRITE_VALID !== 1'b1)
        $fatal(1,"op=%h pc=%h hit=%b rf=%h mem=%h got=%h expected=%h",
               insn,pc,hit,rf,bypass,dut.execute_EX_RESULT,expected);
      n=n+1;
    end
  endtask

  initial begin
`ifdef FAZY_DSP_REG
    force dut.execute_AreaMul_unit_advance=1'b1;
`endif
    // Inject data before the bypass mux. Forcing execute_RS1 here would
    // hide the high-bit gating that is part of the adder operand selection.
    force dut.execute_arbitration_isValid=1'b1;
`ifdef FAZY_EARLY_DECODE
    force dut.decode_INSTRUCTION = insn;
    force dut.execute_arbitration_isStuck = 1'b0;
`else
    force dut.execute_INSTRUCTION=insn;
`endif
    force dut.execute_PC=pc;
    force dut.RegFilePlugin_regFile_spinal_port0=rf;
    force dut.RegFilePlugin_regFile_spinal_port1=rhs;
    force dut.AreaHazard_forward=bypass;
    force dut.memHit0=hit;
    force dut.memHit1=1'b0;
    n=0; seed=4841;
    for (k=0;k<1024;k=k+1) begin
      hit=k[0]; rf=$random(seed); bypass=$random(seed); rhs=$random(seed);
      a=hit ? bypass : rf;
      pc=(k[1] ? PC_MASK : $random(seed)) & PC_MASK;
      case (k[4:2])
        0: imm=32'hffff_f000;
        1: imm=32'h8000_0000;
        2: imm=32'h0000_1000;
        3: imm=32'h0000_0000;
        default: imm=$random(seed) & 32'hffff_f000;
      endcase
      check(imm | 32'h1b7, imm);                   // LUI
      check(imm | 32'h197, pc+imm);                // AUIPC, including carry
      check(32'h0040_01ef, pc+4);                  // JAL link
      check(32'hfff0_81e7, pc+4);                  // JALR link
      if ((dut.AreaFetch_targetBase & PC_MASK) !== (a & PC_MASK) ||
          dut.AreaFetch_targetBase[1:0] !== a[1:0])
        $fatal(1,"JALR base truncated inside PC width");
      check(32'h0020_81b3,a+rhs);                  // ADD
      check(32'h4020_81b3,a-rhs);                  // SUB
      check(32'h8000_8193,a-2048);                 // ADDI
      check(32'h7ff0_8193,a+2047);
      check(32'h0020_b1b3,{31'b0,a<rhs});         // SLTU
      check(32'h0220_81b3,a*rhs);                  // MUL
      check(32'h01f0_d193,a>>31);                 // SRLI
      insn=32'h300f_d1f3; #1;                     // CSRRWI, zimm=31
`ifdef FAZY_EARLY_DECODE
      clk=1; #1; clk=0; #1;
`endif
      if (dut.execute_SRC1 !== 32'd31) $fatal(1,"bad zimm");
      insn=32'h3000_91f3; #1;                     // CSRRW
`ifdef FAZY_EARLY_DECODE
      clk=1; #1; clk=0; #1;
`endif
      if (dut.execute_SRC1 !== a) $fatal(1,"bad CSR source");
      n=n+3;
    end
    $display("PASS upper source checks=%0d",n);
    $finish;
  end
endmodule
