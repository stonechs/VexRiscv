`timescale 1ns/1ps
module redirect_tb;
  parameter integer PC_WIDTH = 13;
  localparam [31:0] MASK = (32'hffff_ffff >> (32-PC_WIDTH)) & 32'hffff_fffc;
  reg [31:0] a,b,insn,pc,dec,trap_pc,expected;
  reg valid,blocked,trap,taken,back,wrong;
  integer k,j,seed,n;
  VexRiscv dut();
  initial begin
    // Leave the comparison, redirect and actual instruction address unforced.
    force dut.decode_INSTRUCTION=32'h00000013;
    force dut.decode_PC=dec;
    force dut.decode_arbitration_isValid=1'b1;
    force dut.AreaFetch_fetchPc_inc=1'b1;
    force dut.execute_INSTRUCTION=insn;
    force dut.execute_PC=pc;
    force dut.execute_RS1=a;
    force dut.execute_RS2=b;
    force dut.execute_AreaBranch_rasPred=1'b0;
    force dut.execute_arbitration_isValid=valid;
    force dut.execute_arbitration_isStuckByOthers=blocked;
    force dut.AreaCsr_jumpInterface_valid=trap;
    force dut.AreaCsr_jumpInterface_payload=trap_pc;
    seed=4843; n=0;
    for (k=0;k<4096;k=k+1) begin
      a=$random(seed);
      b=k[5] ? a : $random(seed);
      pc=$random(seed)&MASK; dec=$random(seed)&MASK;
      trap_pc=$random(seed);
      {valid,blocked,trap,back}=k[3:0];
      // BEQ/BNE/BLT/BGE/BLTU/BGEU with displacement +8 or -8.
      for(j=0;j<6;j=j+1) begin
        insn=back ? 32'hfe000ce3 : 32'h00000463;
        case(j)
          0: begin insn[14:12]=0; taken=a==b; end
          1: begin insn[14:12]=1; taken=a!=b; end
          2: begin insn[14:12]=4; taken=$signed(a)<$signed(b); end
          3: begin insn[14:12]=5; taken=$signed(a)>=$signed(b); end
          4: begin insn[14:12]=6; taken=a<b; end
          5: begin insn[14:12]=7; taken=a>=b; end
        endcase
        wrong=valid && !blocked && (back ^ taken);
        expected=(trap ? trap_pc : wrong ? (pc + (back ? 4 : 8)) : dec+4) & MASK;
        #1;
        if (dut.AreaBranch_jumpInterface_valid !== wrong ||
            dut.iBus_cmd_payload_pc !== expected)
          $fatal(1,"op=%h a=%h b=%h valid=%b block=%b trap=%b redirect=%b want=%b pc=%h want=%h",
            insn,a,b,valid,blocked,trap,dut.AreaBranch_jumpInterface_valid,wrong,dut.iBus_cmd_payload_pc,expected);
        n=n+1;
      end
    end
    $display("PASS redirect priority checks=%0d",n);
    $finish;
  end
endmodule
