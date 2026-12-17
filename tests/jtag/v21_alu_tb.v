`timescale 1ns/1ps
module alu_tb;
reg clk=0,rst=1;
reg [31:0] a,b,expected;
reg sub,uns,z;
integer i;
always #5 clk=~clk;
MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(1'b0),
.io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
.io_loaderDat(32'd0),.io_loaderSel(4'd0),.io_jtag_tms(1'b0),
.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(32'd0));
initial begin
for(i=0;i<10000;i=i+1) begin
a=$random;b=$random;sub=$random;uns=$random;z=0;
case(i%16)
0: begin a=0;b=0;end
1: begin a=32'h80000000;b=32'h7fffffff;end
2: begin a=32'hffffffff;b=1;end
3: begin a=0;b=1;end
endcase
force dut.system_cpu.execute_SRC1=a;
force dut.system_cpu.execute_SRC2=b;
force dut.system_cpu.execute_SRC_USE_SUB_LESS=sub;
force dut.system_cpu.execute_SRC_LESS_UNSIGNED=uns;
force dut.system_cpu.execute_SRC2_FORCE_ZERO=z;
#1;
expected=sub ? a-b : a+b;
if(dut.system_cpu.execute_SRC_ADD_SUB !== expected) $fatal(1,"add/sub mismatch %h %h %b got %h expected %h",a,b,sub,dut.system_cpu.execute_SRC_ADD_SUB,expected);
if(sub && dut.system_cpu.execute_SRC_LESS !== (uns ? (a<b) : ($signed(a)<$signed(b)))) $fatal(1,"less mismatch");
z=1;
force dut.system_cpu.execute_SRC2_FORCE_ZERO=z;
#1;
if(!sub && dut.system_cpu.execute_SRC_ADD_SUB !== a) $fatal(1,"zero mismatch");
end
$display("PASS 10000 randomized arithmetic vectors");$finish;
end
endmodule
