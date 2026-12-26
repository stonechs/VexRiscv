`timescale 1ns/1ps
module upper_src_tb;
  parameter integer PC_WIDTH=13;
  localparam [31:0] PC_MASK = (32'hffff_ffff >> (32-PC_WIDTH)) & 32'hffff_fffc;
  reg [31:0] insn, pc, rf, rhs, imm;
  wire [31:0] a = rf;
  integer k, n, seed;
  GSR GSR(1'b1);
  reg clk=0;
  VexRiscv dut(.io_mainClk(clk));

  task issue(input [31:0] op);
    begin
      insn=op;
      #1; clk=1; #1; clk=0; #1;
      if (dut.execute_INSTRUCTION !== op)
        $fatal(1, "wrong instruction at EX");
    end
  endtask

  task check(input [31:0] op, input [31:0] expected);
    begin
      issue(op);
`ifdef FAZY_DSP_REG
      clk=1; #1; clk=0; #1;
`endif
      if (dut.execute_EX_RESULT !== expected || dut.execute_REGFILE_WRITE_VALID !== 1'b1)
        $fatal(1,"op=%h pc=%h rf=%h got=%h expected=%h",
               insn,pc,rf,dut.execute_EX_RESULT,expected);
      n=n+1;
    end
  endtask

  initial begin
`ifdef FAZY_DSP_REG
    // Advance the DSP and MEM load controls together.
    force dut.memory_arbitration_isStuck=1'b0;
`endif
    // Exercise the actual Decode address muxes and synchronous RF. Fill
    // unused registers with nonzero bits to catch false rs1 reads in U/J.
    force dut.execute_arbitration_isStuck=1'b0;
    force dut.lastStageRegFileWrite_valid=1'b0;
    force dut.decode_INSTRUCTION=insn;
    force dut.execute_PC=pc;
    #1;
    for (k=3;k<32;k=k+1) dut.RegFilePlugin_regFile[k]=32'hdeadbeef;
    n=0; seed=4841;
    for (k=0;k<1024;k=k+1) begin
      rf=$random(seed); rhs=$random(seed);
      dut.RegFilePlugin_regFile[1]=rf;
      dut.RegFilePlugin_regFile[2]=rhs;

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
      if (k < 32) begin
        // Exercise every shift distance through both SRC2 input paths.
        rhs[4:0]=k[4:0];
        dut.RegFilePlugin_regFile[2]=rhs;
        check(32'h0020_91b3, a << k);
        check(32'h0020_d1b3, a >> k);
        check(32'h4020_d1b3, $signed(a) >>> k);
        check(32'h0000_9193 | (k << 20), a << k);
        check(32'h0000_d193 | (k << 20), a >> k);
        check(32'h4000_d193 | (k << 20), $signed(a) >>> k);
        // S-type low bits overlap rd, independent of the store data.
        issue(32'hfe20_a023 | (k << 7));
        if (dut.dBus_cmd_payload_address !== a - 32 + k ||
            dut.dBus_cmd_payload_data !== rhs) $fatal(1, "bad store offset or data");
        n=n+1;
      end
      issue(32'h300f_d1f3);                     // CSRRWI, zimm=31
      if (dut.execute_REGFILE_WRITE_VALID !== 1'b0 ||
          dut.execute_MEMORY_ENABLE !== 1'b0) $fatal(1,"CSR side effect");
      issue(32'h3000_91f3);                     // CSRRW
      if (dut.execute_REGFILE_WRITE_VALID !== 1'b0 ||
          dut.execute_MEMORY_ENABLE !== 1'b0) $fatal(1,"CSR side effect");
      n=n+3;
    end
    $display("PASS upper source checks=%0d",n);
    $finish;
  end
endmodule
