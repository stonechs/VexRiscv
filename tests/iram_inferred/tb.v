`timescale 1ns/1ps
module tb;
reg clk=0, ce=0, ls=0, le=0, lw=0;
reg [31:0] ca=0,la=0,ld=0;
reg [3:0] mask=0;
wire [31:0] cd,lr;
always #5 clk=~clk;
MuraxInstructionDualPort dut(.io_cpuAddress(ca),.io_cpuEnable(ce),.io_cpuData(cd),
 .io_loaderAddress(la),.io_loaderSelect(ls),.io_loaderEnable(le),.io_loaderWrite(lw),
 .io_loaderData(ld),.io_loaderMask(mask),.io_loaderRead(lr),.io_mainClk(clk),.resetCtrl_systemReset(1'b0));
reg [7:0] l0[0:2047],l1[0:2047],l2[0:2047],l3[0:2047];
reg [31:0] model[0:2047],prev;
integer i,j,idx,seed=123456,checks=0;
task read_word(input integer a,input bit loader);
begin
 @(negedge clk);
 ls=loader;ce=!loader;le=loader;lw=0;ca=a*4;la=a*4;
 @(posedge clk);#1;
 if(cd!==model[a] || lr!==model[a]) $fatal(1,"read a=%0d got=%h expected=%h",a,cd,model[a]);
 checks=checks+1;
end
endtask
initial begin
 $readmemb("MuraxJtag.v_toplevel_system_instructionRam_ram_symbol0.bin",l0);
 $readmemb("MuraxJtag.v_toplevel_system_instructionRam_ram_symbol1.bin",l1);
 $readmemb("MuraxJtag.v_toplevel_system_instructionRam_ram_symbol2.bin",l2);
 $readmemb("MuraxJtag.v_toplevel_system_instructionRam_ram_symbol3.bin",l3);
 for(i=0;i<2048;i=i+1) model[i]={l3[i],l2[i],l1[i],l0[i]};
 for(i=0;i<2048;i=i+1) read_word(i,i%2);
 for(i=0;i<10000;i=i+1) begin
  @(negedge clk);
  idx=($random(seed)&2047); ls=1;le=1;lw=1;la=idx*4;ld=$random(seed);mask=$random(seed);
  @(posedge clk);#1;
  for(j=0;j<4;j=j+1) if(mask[j]) model[idx][j*8+:8]=ld[j*8+:8];
  read_word(idx,1);
  read_word(idx,0);
 end
 read_word(1023,0);prev=cd;
 @(negedge clk);ls=0;ce=0;ca=4096;
 @(posedge clk);#1;if(cd!==prev) $fatal(1,"CPU hold");
 @(negedge clk);ls=1;le=0;la=8191;lw=1;mask=15;ld=0;
 @(posedge clk);#1;if(cd!==prev) $fatal(1,"loader hold");
 read_word(1024,1);read_word(2047,0);read_word(0,1);
 for(i=0;i<2048;i=i+1) read_word(i,0);
 $display("PASS inferred RAM init=2048 masked_writes=10000 reads=%0d boundaries/hold PASS",checks);$finish;
end
endmodule
