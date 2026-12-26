// Standalone experiment only. No extra DSP is instantiated by the release.
// A signed 18-bit +1 or -1 times unsigned y, plus zero-extended x.
// For subtraction, bit 32 indicates borrow. Invert it for RISC-V SLTU.
`timescale 1ns/1ps
module mac_tb;
GSR GSR(1'b1);
reg [31:0] x,y;
reg sub;
integer i,seed=518;
wire addSubBit_31_COUT;
  wire [53:0] arithmeticOut;
  MULTALU36X18 #(.MULTALU36X18_MODE(0)) arithmetic(
    .B({4'b0,y}),.A({{17{sub}},1'b1}),.C({22'b0,x}),
    .ASIGN(1'b1),.BSIGN(1'b0),.ACCLOAD(1'b0),.CASI(55'd0),.CLK(1'b0),.CE(1'b1),.RESET(1'b0),.DOUT(arithmeticOut));
  assign addSubBit_31_COUT = arithmeticOut[32] ^ sub;

task check(input [31:0] a,input [31:0] b);
begin
 x=a; y=b; sub=0; #5;
 if({addSubBit_31_COUT,arithmeticOut[31:0]} !== {1'b0,x}+{1'b0,y}) $fatal(1,"add %x %x %x",x,y,arithmeticOut[31:0]);
 sub=1; #5;
 if({addSubBit_31_COUT,arithmeticOut[31:0]} !== {1'b0,x}+{1'b0,~y}+33'd1) $fatal(1,"sub %x %x %x",x,y,arithmeticOut[31:0]);
end
endtask
initial begin
 #125;
 check(0,0);check(-1,-1);check(0,-1);check(-1,0);check('h80000000,1);check('h7fffffff,'h80000000);
 for(i=0;i<4096;i=i+1) check($random(seed),$random(seed));
 $display("PASS MAC 8204"); $finish;
end
endmodule
