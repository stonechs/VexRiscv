`timescale 1ns/1ps
module tb;
reg [31:0] a,b,ordinary=0,sum=0;
reg useSum=0;
reg [1:0] op;
reg zeroShift=0,isProduct=0,mul=0,shift=0,left=0,arithmetic=0,ordinaryReady=0;
wire [31:0] out;
wire ready;
ExMulShift dut(a,b,ordinary,sum,useSum,op,zeroShift,isProduct,mul,shift,left,arithmetic,ordinaryReady,out,ready);
reg [31:0] edges[0:11];
reg [31:0] x,y,expected;
reg signed [63:0] sa,sb,sp;
reg [63:0] up;
integer i,j,k,n,seed=4835,checks=0;
task checkmul(input [31:0] x1,y1);
begin
 a=x1; b=y1; mul=1; shift=0; isProduct=1; left=1; arithmetic=0;
 for(k=0;k<4;k=k+1) begin
  op=k;
  sa=(k==1 || k==2) ? $signed({{32{x1[31]}},x1}) : $signed({32'b0,x1});
  sb=(k==1) ? $signed({{32{y1[31]}},y1}) : $signed({32'b0,y1});
  sp=sa*sb;
  expected=(k==0) ? sp[31:0] : sp[63:32];
  #1;
  if(out !== expected || ready !== 1'b1) $fatal(1,"mul op=%d a=%h b=%h got=%h expected=%h",k,a,b,out,expected);
  checks=checks+1;
 end
end endtask
task checkshift(input [31:0] x1);
begin
 a=x1; mul=0; shift=1; isProduct=0; op=1;
 for(n=0;n<32;n=n+1) begin
  zeroShift=(n==0);
  left=1; arithmetic=0; b=32'b1 << n; expected=x1 << n; #1;
  if(out !== expected || !ready) $fatal(1,"sll a=%h n=%d got=%h expected=%h",a,n,out,expected);
  checks=checks+1;
  left=0; b=32'b1 << ((32-n)%32); expected=x1 >> n; #1;
  if(out !== expected || !ready) $fatal(1,"srl a=%h n=%d got=%h expected=%h",a,n,out,expected);
  checks=checks+1;
  arithmetic=1; expected=$signed(x1) >>> n; #1;
  if(out !== expected || !ready) $fatal(1,"sra a=%h n=%d got=%h expected=%h",a,n,out,expected);
  checks=checks+1;
 end
end endtask
initial begin
 edges[0]=0; edges[1]=1; edges[2]=32'hffffffff; edges[3]=32'h80000000;
 edges[4]=32'h7fffffff; edges[5]=32'h80000001; edges[6]=32'h12345678;
 edges[7]=32'haaaaaaaa; edges[8]=32'h55555555; edges[9]=32'h00010000;
 edges[10]=32'hffff0000; edges[11]=32'h0000ffff;
 for(i=0;i<12;i=i+1) for(j=0;j<12;j=j+1) checkmul(edges[i],edges[j]);
 for(i=0;i<512;i=i+1) begin x=$random(seed); y=$random(seed); checkmul(x,y); end
 for(i=0;i<12;i=i+1) checkshift(edges[i]);
 for(i=0;i<256;i=i+1) begin x=$random(seed); checkshift(x); end
 $display("PASS isolated ExMulShift checks=%0d mul_pairs=656 shift_values=268 amounts=32",checks);
 $finish;
end
endmodule
