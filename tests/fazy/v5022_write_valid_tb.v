// Compare all primary opcode inputs after the real Decode/EX recoding
// against the V5.0.21 predicate. Include disabled writes and MEM holds.
`timescale 1ns/1ps
module write_valid_tb;
  GSR GSR(1'b1);
  reg clk=0, hold=0, firing=0;
  reg [31:0] insn=0, ex;
  reg expected;
  integer op, rd, f, count=0;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0),
    .resetCtrl_mainClkReset(1'b0), .debug_bus_cmd_valid(1'b0),
    .dBus_cmd_ready(1'b1), .dBus_rsp_ready(1'b1), .dBus_rsp_error(1'b0),
    .dBus_rsp_data(32'b0));

  task tick;
    begin #2; clk=1; #2; clk=0; #2; end
  endtask
  task check_mem;
    begin
      if (dut.memory_REGFILE_WRITE_VALID !== expected ||
          dut.lastStageRegFileWrite_payload_address !== ex[11:7] ||
          dut.lastStageRegFileWrite_valid !== (expected && firing))
        $fatal(1,"bad MEM write op=%h hold=%b firing=%b",ex,hold,firing);
    end
  endtask
  initial begin
    force dut.decode_INSTRUCTION=insn;
    force dut.execute_arbitration_isStuck=hold;
    force dut.memory_arbitration_isStuck=hold;
    force dut.memory_arbitration_isFiring=firing;
    for(op=0;op<32;op=op+1)
      for(rd=0;rd<32;rd=rd+1)
        for(f=0;f<8;f=f+1) begin
          insn={17'h12345,f[2:0],rd[4:0],op[4:0],2'b11};
          hold=0; firing=0; tick();
          ex=dut.execute_INSTRUCTION;
          if (^ex === 1'bx || ex[31:7] !== insn[31:7]) $fatal(1,"bad EX capture");
          expected=ex[6:0]!=7'h73 && (|ex[11:7]) &&
            ((ex[6] && ex[3]) || (ex[12] && ex[4]) || (ex[13] && ex[4]) ||
             ((ex & 32'h50)==32'h10) || ex[3:2]==2'b01 || ((ex & 32'h28)==0));
          if (dut.execute_REGFILE_WRITE_VALID !== expected)
            $fatal(1,"bad EX write insn=%h ex=%h expected=%b",insn,ex,expected);
          // Give the next EX instruction the opposite rd enable.
          insn=expected ? 32'h00000013 : 32'h00000093;
          tick(); check_mem();
          hold=1; tick(); check_mem();
          hold=0; firing=1; #1; check_mem();
          count=count+1;
        end
    $display("PASS write valid EX, MEM, hold and RF checks=%0d",count);
    $finish;
  end
endmodule
