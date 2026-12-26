`timescale 1ns/1ps
module shared_result_tb;
  GSR GSR(1'b1);
  reg clk=0,advance=0;
  reg [31:0] logicData,csrData,sum,factor;
  reg useLogic,useSum,slt,less;
  reg [1:0] op;
  reg zeroShift,mul,shift,left,arithmetic,ordinaryReady;
  wire [31:0] result;
  wire ready;
  ExMulShift dut(.logicData(logicData),.csrData(csrData),.sum(sum),.factor(factor),
    .useLogic(useLogic),.useSum(useSum),.slt(slt),.less(less),.op(op),
    .zeroShift(zeroShift),.mul(mul),.shift(shift),.left(left),
    .arithmetic(arithmetic),.ordinaryReady(ordinaryReady),.advance(advance),
    .writeData(result),.readyInMem(ready),.io_mainClk(clk),.resetCtrl_systemReset(1'b0));
  reg [31:0] a,b,expected,held;
  reg signed [63:0] sa,sb,product;
  integer i,j,k,seed=4847,checks=0;
  task check(input [31:0] value, input freeze);
    begin
      advance=!freeze;
      #2;
      if(checks && result !== held)
        $fatal(1,"result changed before edge got=%h held=%h",result,held);
      clk=1; #2;
      if(!freeze) held=value;
      if(result !== held)
        $fatal(1,"op=%d mul=%b shift=%b freeze=%b got=%h expected=%h",
          op,mul,shift,freeze,result,held);
      if(ready !== (ordinaryReady || mul || shift)) $fatal(1,"ready mismatch");
      clk=0; #2; checks=checks+1;
    end
  endtask
  initial begin
    for(i=0;i<256;i=i+1) begin
      logicData=$random(seed); csrData=$random(seed); sum=$random(seed);
      factor=1; mul=0; shift=0; left=0; arithmetic=0;
      op=0; zeroShift=0;
      for(j=0;j<16;j=j+1) begin
        useLogic=j[0]; useSum=j[1]; slt=j[2]; less=j[3]; ordinaryReady=j[0];
        expected=(useLogic ? logicData : 0) | (useSum ? sum : 0) |
          csrData | (slt && less);
        check(expected,0);
        // Change all inputs while CE is low.
        sum=~sum; csrData=~csrData; logicData=~logicData;
        check(~expected,1);
        sum=~sum; csrData=~csrData; logicData=~logicData;
      end
      a=$random(seed); b=$random(seed);
      useLogic=0; useSum=0; slt=0; less=0; csrData=a; factor=b;
      mul=1; shift=0;
      for(k=0;k<4;k=k+1) begin
        op=k;
        sa=(k==1 || k==2) ? $signed({{32{a[31]}},a}) : $signed({32'b0,a});
        sb=(k==1) ? $signed({{32{b[31]}},b}) : $signed({32'b0,b});
        product=sa*sb;
        check(k==0 ? product[31:0] : product[63:32],0);
      end
      mul=0; shift=1; op=1;
      for(k=0;k<32;k=k+1) begin
        zeroShift=(k==0); left=1; arithmetic=0; factor=32'b1<<k;
        check(a<<k,0);
        left=0; factor=32'b1<<((32-k)%32);
        check(a>>k,0);
        arithmetic=1; check($signed(a)>>>k,0);
      end
    end
    $display("PASS registered shared result checks=%0d",checks);
    $finish;
  end
endmodule
