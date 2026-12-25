
`timescale 1ns/1ps
module system_decode_tb;
 reg [31:0] insn;
 integer f,rd,rs,c,n;
 VexRiscv dut();
 initial begin
   force dut.execute_INSTRUCTION=insn;
   force dut.execute_arbitration_isValid=1'b1;
   force dut.execute_arbitration_isStuckByOthers=1'b0;
   n=0;
   for(f=1;f<=7;f=f+1) if(f!=4)
   for(rd=0;rd<32;rd=rd+1)
   for(rs=0;rs<32;rs=rs+1)
   for(c=0;c<4;c=c+1) begin
      case(c) 0:insn=0; 1:insn=12'h300; 2:insn=12'h305; 3:insn=12'hfff; endcase
      insn=(insn<<20)|(rs<<15)|(f<<12)|(rd<<7)|32'h73;
      #1;
      if(dut.execute_REGFILE_WRITE_VALID !== 1'b0 ||
         dut.execute_MEMORY_ENABLE !== 1'b0 ||
         dut.AreaBranch_jumpInterface_valid !== 1'b0)
         $fatal(1,"SYSTEM side effect insn=%h wr=%b mem=%b jump=%b",insn,
         dut.execute_REGFILE_WRITE_VALID,dut.execute_MEMORY_ENABLE,dut.AreaBranch_jumpInterface_valid);
      n=n+1;
   end

   for(f=1;f<=7;f=f+1) if(f!=4)
   for(c=0;c<4096;c=c+1) begin
      insn=(c<<20)|((c%32)<<15)|(f<<12)|(((c/32)%32)<<7)|32'h73;
      #1;
      if(dut.execute_REGFILE_WRITE_VALID !== 1'b0 ||
         dut.execute_MEMORY_ENABLE !== 1'b0 ||
         dut.AreaBranch_jumpInterface_valid !== 1'b0)
         $fatal(1,"CSR address side effect insn=%h",insn);
      n=n+1;
   end
   for(c=0;c<3;c=c+1) begin
      case(c) 0:insn=32'h00000073; 1:insn=32'h00100073; 2:insn=32'h30200073; endcase
      #1;
      if(dut.execute_REGFILE_WRITE_VALID !== 1'b0 ||
         dut.execute_MEMORY_ENABLE !== 1'b0 ||
         dut.AreaBranch_jumpInterface_valid !== 1'b0) $fatal(1,"SYSTEM side effect %h",insn);
      n=n+1;
   end
   $display("PASS system decode checks=%0d",n); $finish;
 end
endmodule
