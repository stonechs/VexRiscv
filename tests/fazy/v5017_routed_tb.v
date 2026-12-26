// V5.0.17 default GW1NSR-4C post-route functional check, without SDF.
// Hierarchical names refer to the Gowin V1.9.11.03 Education netlist.
// Inject instruction RAM and RF outputs, hold bus response data stable,
// and sample the actual RF write-port input after decode and execution.
// Force pipeline enables to isolate the datapath from bus handshakes.
`timescale 1ns/1ps
module routed_tb;
 reg clk=0, advance=1;
 reg [31:0] inst=0,a=0,b=0,raw=0;
 integer n=0,k,l,seed=17017;
 reg [31:0] shifted;
 reg signed [63:0] sa,sb,prod;
 murax_tangnano4k_jtag dut(.clk27M(1'b0),.reset_n(1'b1),.tck_pad_i(1'b0),.tms_pad_i(1'b0),.tdi_pad_i(1'b0));
 wire [23:0] bHi=b[31:8]; wire [6:0] bLo=b[7:1]; wire b0=b[0];
 wire [31:0] wb=dut.\murax/system_cpu/RegFilePlugin_regFile_RegFilePlugin_regFile_0_0_s .DI;
 task pulse;
 begin #20; clk=1; #20; clk=0; #20; end
 endtask
 task check(input [31:0] op, input [31:0] expected);
 begin
  inst=op; pulse(); pulse();
  if(wb !== expected) $fatal(1,"op=%h a=%h b=%h raw=%h result=%h want=%h",op,a,b,raw,wb,expected);
  n=n+1;
  advance=0; inst=32'h022091b3; pulse();
  if(wb !== expected) $fatal(1,"hold op=%h result=%h want=%h",op,wb,expected);
  n=n+1;advance=1;
 end
 endtask
 initial begin
  force dut.sys_clk=clk;
  force dut.system_instructionRam_io_loaderRead=inst;
  force dut.\murax/execute_arbitration_isValid_7 =1'b1;
  force dut.\murax/system_cpu/memory_arbitration_isValid_7 =advance;
  force dut.\murax/system_cpu/RegFilePlugin_regFile_spinal_port0 =a;
  force dut.\murax/RegFilePlugin_regFile_spinal_port1 =bHi;
  force dut.\murax/system_cpu_dBus_cmd_payload_data [7:1]=bLo;
  force dut.\murax/system_apbBridge_io_apb_PWDATA [0]=b0;
  force dut.\murax/system_apbBridge_io_pipelinedMemoryBus_rsp_valid =0;
  force dut.\murax/system_tickRead =0;
  force dut.system_spRam_io_bus_rsp_payload_data=raw;
  #150;
  for(k=0;k<128;k=k+1) begin
   a=$random(seed);b=$random(seed);b[4:0]=k[4:0];
   check(32'h002081b3,a+b); check(32'h402081b3,a-b);
   check(32'h0020c1b3,a^b); check(32'h0020e1b3,a|b);check(32'h0020f1b3,a&b);
   check(32'h0020a1b3,$signed(a)<$signed(b));check(32'h0020b1b3,a<b);
   check(32'h002091b3,a<<b[4:0]);check(32'h0020d1b3,a>>b[4:0]);check(32'h4020d1b3,$signed(a)>>>b[4:0]);
   sa=$signed(a);sb=$signed(b);prod=sa*sb;
   check(32'h022081b3,prod[31:0]);check(32'h022091b3,prod[63:32]);
   sb={32'b0,b};prod=sa*sb;check(32'h0220a1b3,prod[63:32]);
   sa={32'b0,a};prod=sa*sb;check(32'h0220b1b3,prod[63:32]);
   raw=$random(seed);
   for(l=0;l<4;l=l+1) begin
    a=32'h2000+l;shifted=raw>>(8*l);
    check(32'h00008183,{{24{shifted[7]}},shifted[7:0]});
    check(32'h0000c183,{24'd0,shifted[7:0]});
    if(!l[0])begin
     check(32'h00009183,{{16{shifted[15]}},shifted[15:0]});
     check(32'h0000d183,{16'd0,shifted[15:0]});
    end
    if(l==0)check(32'h0000a183,raw);
   end
  end
  $display("PASS routed datapath and hold checks=%0d",n);$finish;
 end
endmodule
