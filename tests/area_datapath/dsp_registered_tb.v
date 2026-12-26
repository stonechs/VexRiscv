`timescale 1ns/1ps
module dsp_tb;
 GSR GSR(1'b1);
 reg clk=0, advance=1;
 reg [31:0] a=32'h12345678,b=1,sum=0;
 reg useLogic=0,slt=0,less=0,zeroShift=0,mul=0,shift=0,left=0,arithmetic=0;
 reg [1:0] op=0;
 wire [31:0] result; wire ready;
 ExMulShift dut(.logicData(a),.factor(b),.sum(sum),.useLogic(useLogic),.slt(slt),.less(less),
`ifndef FAZY_PRE_5017
   .fill(1'b0),.sign(1'b0),
`endif
   .op(op),.zeroShift(zeroShift),.mul(mul),.shift(shift),.left(left),.arithmetic(arithmetic),.ordinaryReady(1'b1),.advance(advance),.writeData(result),.readyInMem(ready),.io_mainClk(clk),.resetCtrl_systemReset(1'b0));
 integer i,j,k,n=0,seed=506;
 reg [31:0] expected,x,y;
 reg signed [63:0] sa,sb,product;
 task tick(input [31:0] exp);
 begin
  #2;clk=1;#2;
  if(result !== exp || ready !== 1'b1) begin
   $fatal(1,"op=%d a=%h b=%h mul=%b shift=%b left=%b got=%h exp=%h",op,a,b,mul,shift,left,result,exp);
  end
  n=n+1;clk=0;#2;
 end endtask
 initial begin
  // Give the vendor mux primitive a select transition before sampling.
  #1; useLogic=1; #9; clk=1; #10;
  if(result !== a) $fatal(1,"ordinary mismatch");
  advance=0;a=32'hdeadbeef;clk=0;#10;clk=1;#10;
  if(result !== 32'h12345678) $fatal(1,"CE hold mismatch");
  clk=0;#2;advance=1;
  for(i=0;i<1024;i=i+1) begin
   x=$random(seed);y=$random(seed);
   a=x;sum=y;b=1;useLogic=1;mul=0;shift=0;slt=0;
   tick(x);
   useLogic=0;tick(y);
   slt=1;less=0;tick(0);less=1;tick(1);
   slt=0;useLogic=1;
   a=x;b=y;mul=1;left=1;
   for(j=0;j<4;j=j+1) begin
    op=j;
    sa=(j==1 || j==2) ? $signed({{32{x[31]}},x}) : $signed({32'b0,x});
    sb=(j==1) ? $signed({{32{y[31]}},y}) : $signed({32'b0,y});
    product=sa*sb;expected=(j==0) ? product[31:0] : product[63:32];tick(expected);
   end
   // Freeze a high-word result while the next op requests the low word.
   advance=0;mul=0;shift=0;op=0;b=1;a=~x;
   tick(expected);
   advance=1;shift=1;a=x;
   for(k=0;k<32;k=k+1) begin
    zeroShift=k==0;left=1;arithmetic=0;b=32'b1<<k;tick(x<<k);
    left=0;b=32'b1<<((32-k)%32);tick(x>>k);
    arithmetic=1;tick($signed(x)>>>k);
   end
   shift=0;arithmetic=0;
  end
  $display("PASS DSP clock/CE checks=%0d",n);$finish;
 end
endmodule
