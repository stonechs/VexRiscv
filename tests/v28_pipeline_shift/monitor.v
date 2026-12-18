`timescale 1ns/1ps
module pipeline_monitor;
 integer accepted=0, consecutive=0, independent=0, overlap=0;
 reg prior_shift=0;
 reg [4:0] prior_rd=0;
 wire [31:0] insn=pipeline_shift_tb.dut.system_cpu.execute_INSTRUCTION;
 wire fire=pipeline_shift_tb.dut.system_cpu.execute_arbitration_isFiring;
 wire shift=pipeline_shift_tb.dut.system_cpu.execute_SHIFT_CTRL != 0;
 wire memfire=pipeline_shift_tb.dut.system_cpu.memory_arbitration_isFiring;
 wire [1:0] memctrl=pipeline_shift_tb.dut.system_cpu.memory_SHIFT_CTRL;
 always @(posedge pipeline_shift_tb.clk) if (!pipeline_shift_tb.rst) begin
   if (fire && shift) begin
     accepted=accepted+1;
     if (prior_shift) begin
       consecutive=consecutive+1;
       if (prior_rd==0 || (insn[19:15]!=prior_rd &&
           (insn[6:0]!=7'h33 || insn[24:20]!=prior_rd)))
         independent=independent+1;
     end
     if (memfire && memctrl!=0) overlap=overlap+1;
   end
   prior_shift=fire && shift;
   if(fire && shift) prior_rd=insn[11:7];
 end
 final $display("PIPE SHIFT accepted=%0d consecutive=%0d independent=%0d overlap=%0d",
 accepted,consecutive,independent,overlap);
endmodule
