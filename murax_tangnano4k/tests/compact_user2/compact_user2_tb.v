`timescale 1ns/1ps
// Simulation-only board stubs. The actual USER1 loader and board access logic are tested.
module GW_JTAG(input tck_pad_i,tms_pad_i,tdi_pad_i, output tdo_pad_o,tck_o,tdi_o,
 output test_logic_reset_o,run_test_idle_er1_o,run_test_idle_er2_o,shift_dr_capture_dr_o,
 pause_dr_o,update_dr_o,enable_er1_o,enable_er2_o,input tdo_er1_i,tdo_er2_i);
 assign {tdo_pad_o,tck_o,tdi_o,test_logic_reset_o,run_test_idle_er1_o,run_test_idle_er2_o,
 shift_dr_capture_dr_o,pause_dr_o,update_dr_o,enable_er1_o,enable_er2_o}=11'd0;
endmodule
module MuraxJtag(input io_asyncReset,io_mainClk,io_loaderHold,io_loaderCyc,io_loaderWe,
 input [31:0] io_loaderAdr,io_loaderDat,input [3:0] io_loaderSel,
 output [31:0] io_loaderRdt,io_debugPc, output [39:0] io_debugMailbox,
 input io_jtag_tck,io_jtag_tdi,io_jtag_tms,output io_jtag_tdo,
 input io_gpioA_read,output io_gpioA_write,io_gpioA_writeEnable);
 reg [31:0] mem[0:3071];
 reg [31:0] pc=32'h1234abcd;
 reg [39:0] mailbox=40'h5a12345678;
 assign io_debugPc=pc;
 assign io_debugMailbox=mailbox;
 assign io_loaderRdt=mem[io_loaderAdr[13:2]];
 assign io_gpioA_write=0,io_gpioA_writeEnable=0,io_jtag_tdo=0;
 always @(posedge io_mainClk)
  if(io_loaderHold && io_loaderCyc && io_loaderWe)
   mem[io_loaderAdr[13:2]] <= io_loaderDat;
endmodule

module compact_user2_tb;
 reg clk=0, tck=0, reset_n=0, tdi=0, shift=0, update=0, u1=1, u2=0;
 wire tdo,led;
 reg tdo_pad; reg tap_tdi_reg=0;
 reg [32:0] sampled;
 reg [31:0] snap, expected;
 integer i,k; reg change_during_scan=0;
 always #19 clk=~clk;
 always #500 tck=~tck;
 always @(posedge clk) if (!dut.sys_rst && dut.murax.io_loaderCyc && (!dut.hold_soc || !dut.ram_address_valid)) $fatal(1,"Invalid access reached RAM");
 always @(negedge tck) tdo_pad <= dut.tap_tdo;
 always @(posedge tck) tap_tdi_reg <= tdi;
 murax_tangnano4k_jtag dut(.clk27M(clk),.reset_n(reset_n),.tck_pad_i(tck),
 .tms_pad_i(1'b0),.tdi_pad_i(tdi),.tdo_pad_o(tdo),.LED(led));
 task scan1(input [32:0] token, output [32:0] result);
 integer b;
 begin
  @(negedge tck); shift=0;update=0;u1=1;u2=0;tdi=0;
  @(posedge tck); @(negedge tck); @(posedge tck); #1 shift=1;
  for(b=0;b<33;b=b+1) begin
   @(negedge tck);tdi=token[b];
   @(posedge tck);result[b]=tdo_pad;
  end
  @(negedge tck);shift=0;
  @(posedge tck);#1 update=1;
  @(posedge tck);#1 update=0;
  repeat(3) @(posedge tck);
 end endtask
 task scan2(output [31:0] result);
 integer b;
 begin
  @(negedge tck);u1=0;u2=1;shift=0;update=0;tdi=0;
  repeat(3) @(posedge tck);
  @(negedge tck);@(posedge tck);@(negedge tck);@(posedge tck);#1 shift=1;
  for(b=0;b<32;b=b+1) begin
   @(negedge tck);@(posedge tck);result[b]=tdo_pad;
   if(change_during_scan && b==8) begin dut.murax.pc=32'hffff5678; dut.murax.mailbox=40'hc300000000; end
  end
  @(negedge tck);shift=0;@(posedge tck);u2=0;u1=1;
 end endtask
 task setaddr(input [23:0] a);
 begin scan1({1'b1,8'h01,a},sampled); end endtask
 task readword(input [23:0] a, input [31:0] value);
 begin
  setaddr(a);scan1({1'b1,8'h03,24'd0},sampled);
  scan1({1'b1,8'h06,24'd0},sampled);
  if(sampled[31:0] !== value) $fatal(1,"read %h expected %h got %h",a,value,sampled[31:0]);
 end endtask
 initial begin
  force dut.tap_tck=tck;force dut.tap_tdi=tap_tdi_reg;
  force dut.tap_shift=shift;force dut.tap_update=update;
  force dut.tap_user1=u1;force dut.tap_user2=u2;
  repeat(8) @(posedge clk);reset_n=1;repeat(8) @(posedge clk);
  // Live mailbox is readable with the CPU running.
  readword(24'h003000,32'h12345678);
  if(dut.hold_soc) $fatal(1,"mailbox read halted CPU");
  dut.murax.mailbox=40'ha6deadbeef;
  readword(24'h003000,32'hdeadbeef);
  // RAM is unavailable while running, and mailbox is read-only.
  setaddr(24'h002000);scan1({1'b1,8'h03,24'd0},sampled);
  if(!dut.loader_status[2]) $fatal(1,"running RAM access not rejected");
  // Writes to mailbox are rejected even while held; never reach RAM.
  scan1({1'b1,8'h04,24'd0},sampled);
  if(!dut.hold_soc) $fatal(1,"hold failed");
  setaddr(24'h002000);scan1({1'b1,8'h02,24'd0},sampled);
  scan1({1'b0,32'hcafef00d},sampled);
  readword(24'h002000,32'hcafef00d);
  setaddr(24'h003000);scan1({1'b1,8'h02,24'd0},sampled);
  scan1({1'b0,32'hffffffff},sampled);
  if(!dut.loader_status[2]) $fatal(1,"mailbox write not rejected");
  if(dut.murax.mailbox !== 40'ha6deadbeef) $fatal(1,"mailbox changed");
  scan1({1'b1,8'h04,24'd0},sampled); // clear sticky errors
  setaddr(24'h003001);
  if(!dut.loader_status[1]) $fatal(1,"unaligned mailbox accepted");
  scan1({1'b1,8'h04,24'd0},sampled);
  setaddr(24'h003004);
  if(!dut.loader_status[1]) $fatal(1,"out-of-range address accepted");
  scan1({1'b1,8'h04,24'd0},sampled);
  scan1({1'b1,8'h05,24'd0},sampled);
  // Check every compact bit including bit 0 and bit 31.
  for(i=0;i<24;i=i+1) begin
   dut.murax.pc=32'hffff0000 | (16'h1 << (i%16));
   dut.murax.mailbox={8'h1 << (i%8),32'h76543210};
   repeat(5) @(posedge clk);
   scan2(snap);
   if(snap[31:24] !== (8'h1 << (i%8)) ||
      snap[23:8] !== (16'h1 << (i%16)) || snap[7:0] !== dut.loader_status)
    $fatal(1,"compact scan %d mismatch %h status %h",i,snap,dut.loader_status);
  end
  dut.murax.pc=32'h1234abcd; dut.murax.mailbox=40'h5a12345678;
  repeat(5) @(posedge clk);change_during_scan=1;scan2(snap);change_during_scan=0;
  if(snap[31:8] !== 24'h5aabcd) $fatal(1,"USER2 snapshot changed during scan: %h",snap);
  $display("PASS compact USER2 and USER1 mailbox/RAM guard");$finish;
 end
 initial begin #1000000000;$fatal(1,"timeout");end
endmodule
