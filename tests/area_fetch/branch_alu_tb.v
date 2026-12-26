`timescale 1ns/1ps
module branch_alu_tb;
  GSR GSR(1'b1);
  reg clk=0, rst=1;
  reg [31:0] a,b,insn;
  integer i;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(1'b0));
  // Only drive the EX instruction and forwarded operands. Let the actual
  // opcode masks choose SRC1/SRC2, ALU function, branch control and write enable.
  task check_alu(input [31:0] op, input [31:0] result);
    begin
      insn=op;
      #1;
`ifdef FAZY_DSP_REG
      clk=1; #1; clk=0; #1;
`endif
      if(dut.system_cpu.execute_REGFILE_WRITE_VALID !== 1'b1 ||
         dut.system_cpu.execute_EX_RESULT !== result)
        $fatal(1,"op=%h a=%h b=%h got=%h expected=%h",insn,a,b,
               dut.system_cpu.execute_EX_RESULT,result);
    end
  endtask
  task check_branch(input [31:0] op, input take);
    begin
      insn=op;
      #1;
      if(dut.system_cpu.execute_REGFILE_WRITE_VALID !== 1'b0 ||
         dut.system_cpu.execute_AreaBranch_taken !== take)
        $fatal(1,"op=%h a=%h b=%h expected taken=%b without write",insn,a,b,take);
    end
  endtask
  initial begin
`ifdef FAZY_DSP_REG
    // Advance the DSP and MEM load controls together.
    force dut.system_cpu.memory_arbitration_isStuck=1'b0;
`endif
    force dut.system_cpu.execute_arbitration_isValid=1'b1;
    force dut.system_cpu.execute_RS1=a;
    force dut.system_cpu.execute_RS2=b;
    force dut.system_cpu.execute_INSTRUCTION=insn;
    for(i=0;i<1024;i=i+1) begin
      a=$random;
      case(i%4)
        0: b=a;
        1: b=a^(32'b1<<((i/4)%32));
        2: b=~a;
        3: b=$random;
      endcase
      check_alu(32'h0020c1b3, a^b);                 // xor x3,x1,x2
      check_branch(32'h00208263, a==b);            // beq x1,x2,+4
      check_alu(32'h0020e1b3, a|b);
      check_branch(32'hfe209ee3, a!=b);            // bne x1,x2,-4
      check_alu(32'h0020f1b3, a&b);
      check_alu(32'hfff0c193, ~a);                 // xori x3,x1,-1
      check_alu(32'h8000e193, a|32'hfffff800);
      check_alu(32'h7ff0f193, a&32'h7ff);
      check_alu(32'h002081b3, a+b);
      check_alu(32'h402081b3, a-b);
      check_alu(32'h0020a1b3, {31'b0, $signed(a) < $signed(b)}); // SLT
      check_alu(32'h0020b1b3, {31'b0, a < b});                   // SLTU
      check_alu(32'hfff0a193, {31'b0, $signed(a) < -32'sd1});    // SLTI
      check_alu(32'hfff0b193, {31'b0, a < 32'hffffffff});        // SLTIU
    end
    $display("PASS branch/ALU decode: 14336 cases");
    $finish;
  end
endmodule
