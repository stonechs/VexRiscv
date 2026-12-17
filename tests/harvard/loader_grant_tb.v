`timescale 1ns/1ps
module GW_JTAG(input tck_pad_i,tms_pad_i,tdi_pad_i, output tdo_pad_o,
 output tck_o,tdi_o,test_logic_reset_o,run_test_idle_er1_o,run_test_idle_er2_o,
 shift_dr_capture_dr_o,pause_dr_o,update_dr_o,enable_er1_o,enable_er2_o,
 input tdo_er1_i,tdo_er2_i);
 assign {tdo_pad_o,tck_o,tdi_o,test_logic_reset_o,run_test_idle_er1_o,
 run_test_idle_er2_o,shift_dr_capture_dr_o,pause_dr_o,update_dr_o,enable_er1_o,enable_er2_o}=0;
endmodule
module loader_grant_tb;
 reg clk=0, reset_n=0, hold=0, cyc=0;
 wire tdo, led;
 always #10 clk=~clk;
 murax_tangnano4k_jtag dut(.clk27M(clk),.reset_n(reset_n),.tck_pad_i(1'b0),
  .tms_pad_i(1'b0),.tdi_pad_i(1'b0),.tdo_pad_o(tdo),.LED(led));
 initial begin
  force dut.hold_soc=hold;
  force dut.loader_cyc=cyc;
  force dut.loader_we=1'b1;
  force dut.loader_adr=32'd0;
  force dut.loader_dat=32'h12345678;
  force dut.loader_sel=4'hf;
  repeat(4) @(negedge clk); reset_n=1;
  repeat(80) @(negedge clk);
  hold=1; cyc=1;
  repeat(7) begin
   @(negedge clk);
   if(dut.murax.io_loaderHold || dut.loader_ack) $fatal(1,"early grant");
  end
  repeat(3) @(negedge clk);
  if(!dut.murax.io_loaderHold || !dut.murax.resetCtrl_systemReset || !dut.loader_ack)
   $fatal(1,"grant without reset or acknowledgement");
  if({dut.murax.system_ram.ram_symbol3[0],dut.murax.system_ram.ram_symbol2[0],
      dut.murax.system_ram.ram_symbol1[0],dut.murax.system_ram.ram_symbol0[0]} !== 32'h12345678)
   $fatal(1,"loader write failed");
  hold=0; cyc=0; #1;
  if(dut.murax.io_loaderHold || dut.loader_ack) $fatal(1,"grant not released");
  repeat(10) @(negedge clk);
  if(!dut.murax.resetCtrl_systemReset) $fatal(1,"reset released early");
  repeat(70) @(negedge clk);
  if(dut.murax.resetCtrl_systemReset) $fatal(1,"reset not released");
  $display("PASS loader grant reset/write/release"); $finish;
 end
endmodule
