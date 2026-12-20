`timescale 1ns/1ps
module tb_rtl;
reg [31:0] base, insn, addr;
reg [11:0] imm;
reg [1:0] expected;
integer i,j;
MuraxJtag dut(.io_mainClk(1'b0),.io_asyncReset(1'b1),.io_loaderHold(1'b0),
.io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
.io_loaderDat(32'd0),.io_loaderSel(4'd0),.io_jtag_tms(1'b0),
.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(32'd0));
task check;
begin
#1;
imm=insn[5] ? {insn[31:25],insn[11:7]} : insn[31:20];
addr=base+{{20{imm[11]}},imm};
expected={addr[31:20]==12'hf00,addr[31:12]==20'h80002};
if(dut.system_cpu__zz_system_mainBusDecoder_logic_hits_0 !== expected)
$fatal(1,"base=%h insn=%h addr=%h actual=%b expected=%b",base,insn,addr,dut.system_cpu__zz_system_mainBusDecoder_logic_hits_0,expected);
end endtask
initial begin
force dut.system_cpu.execute_RS1 = base;
force dut.system_cpu.execute_INSTRUCTION = insn;
for(j=0;j<6;j=j+1) begin
for(i=0;i<4096;i=i+1) begin
case(j)
0:base=32'h80001000; 1:base=32'h80002000; 2:base=32'h80003000;
3:base=32'heffff000; 4:base=32'hf0000000; 5:base=32'hf0100000;
endcase
base=base | ((i*17)&4095);
insn=0; insn[31:20]=i; check;
insn=0; insn[31:25]=i>>5; insn[11:7]=i; insn[5]=1; check;
end end
for(i=0;i<100000;i=i+1) begin
case(i%4)
0:base=32'h80002000 | ($random & 4095);
1:base=32'h80003000 | ($random & 4095);
2:base=32'hf0000000 | ($random & 32'hfffff);
3:base=$random;
endcase
insn=$random; check;
end
$display("PASS generated RTL 149152 vectors"); $finish;
end
endmodule
