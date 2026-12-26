// V5.0.17 and V5.0.18 default GW1NSR-4C post-route functional check, without SDF.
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
`ifdef FAZY_5018
 reg [31:0] host, storeWord, pc;
 reg hold, stalled;
 wire [2:0] loaderState={2'b00,hold};
 wire [12:2] pcUpper=pc[12:2];
 wire [15:0] storeLo = dut.\murax/system_spRam/gowinSp16 .DI[15:0];
 wire [15:0] storeHi = dut.\murax/system_spRam/gowinSp16_1 .DI[15:0];
 wire [4:0] second = dut.\murax/system_cpu/RegFilePlugin_regFile_RegFilePlugin_regFile_0_0_s0 .ADB[9:5];
`endif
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
`ifdef FAZY_5022
  force dut.\murax/system_cpu/execute_arbitration_isValid_7 =1'b1;
`else
  force dut.\murax/execute_arbitration_isValid_7 =1'b1;
`endif
`ifdef FAZY_5018
  force dut.\murax/memory_arbitration_isValid_7 =advance;
  force dut.\murax/system_cpu/RegFilePlugin_regFile_RegFilePlugin_regFile_0_0_s0 .DO=b;
`else
  force dut.\murax/system_cpu/memory_arbitration_isValid_7 =advance;
  force dut.\murax/RegFilePlugin_regFile_spinal_port1 =bHi;
  force dut.\murax/system_cpu_dBus_cmd_payload_data [7:1]=bLo;
  force dut.\murax/system_apbBridge_io_apb_PWDATA [0]=b0;
`endif
  force dut.\murax/system_cpu/RegFilePlugin_regFile_spinal_port0 =a;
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
`ifdef FAZY_5018
  force dut.loader_status=loaderState;
  force dut.loader_dat=host;
  force dut.\murax/system_cpu/execute_arbitration_isStuck =stalled;
  force dut.\murax/system_cpu/decode_to_execute_PC =pcUpper;
  for(k=0;k<128;k=k+1) begin
   pc=$random(seed)&32'h1ffc; a=0; b=$random(seed); host=$random(seed);
   stalled=0; hold=0;
   check(32'h00000197,pc); // AUIPC
   for(l=0;l<3;l=l+1) begin
    inst=32'h00208023 | (l<<12); pulse();
    case(l)
     0: storeWord={4{b[7:0]}};
     1: storeWord={2{b[15:0]}};
     2: storeWord=b;
    endcase
    hold=0; #5;
    if({storeHi,storeLo}!==storeWord) $fatal(1,"store size=%0d got=%h expected=%h",l,{storeHi,storeLo},storeWord);
    hold=1; #5;
    if({storeHi,storeLo}!==host) $fatal(1,"loader word %h",{storeHi,storeLo});
    hold=0; n=n+2;
   end
   inst=32'h000001e7 | ((k&31)<<15); pulse();
   inst=32'h00000033 | (((~k)&31)<<20); stalled=1; #5;
   if(second!==k[4:0]) $fatal(1,"held JALR tag %h",second);
   stalled=0; #5;
   if(second!==~k[4:0]) $fatal(1,"next tag %h",second);
   n=n+2;
  end
`endif
  $display("PASS routed datapath and hold checks=%0d",n);$finish;
 end
endmodule
