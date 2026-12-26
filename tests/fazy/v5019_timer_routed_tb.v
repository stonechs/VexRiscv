// GW1NSR-4C, Gowin Education 1.9.11.03. Exercise the routed incrementer
// and FF priorities with injected count, CE and synchronous reset. No SDF.
`timescale 1ns/1ps
module timer_routed_tb;
  reg clk=0, enable=1, clear=0;
  reg [31:0] seed;
  integer i;
  murax_tangnano4k_jtag dut(.clk27M(1'b0),.reset_n(1'b1),
    .tck_pad_i(1'b0),.tms_pad_i(1'b0),.tdi_pad_i(1'b0));
  wire [31:0] count = dut.\murax/system_timer_io_cycleCount ;
  task verify(input [31:0] expected);
    begin
      #20; clk=1; #20; clk=0; #20;
      release dut.\murax/system_timer_io_cycleCount ;
      #10;
      if(count!==expected) $fatal(1,"count=%h expected=%h",count,expected);
    end
  endtask
  initial begin
    force dut.sys_clk=clk;
    force dut.\murax/system_timer/running =enable;
    force dut.\murax/system_timer/n370_3 =clear;
    #150;
    for(i=1;i<=32;i=i+1) begin
      seed=32'hffffffff >> (32-i);
      force dut.\murax/system_timer_io_cycleCount =seed;
      enable=1; clear=0; verify(seed+1);
      enable=0; verify(seed+1);
      enable=1; clear=1; verify(0);
    end
    $display("PASS routed timer checks=96");
    $finish;
  end
endmodule
