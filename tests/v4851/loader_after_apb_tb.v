`timescale 1ns/1ps
// A real APB transaction followed by loader ownership and synchronous RAM reads.
module loader_after_apb_tb;
  GSR GSR(1'b1);
  reg clk=0, rst=1, hold=1, cyc=0, we=0;
  reg [31:0] la=0, ld=0;
  reg [3:0] ls=15;
  wire [31:0] lr;
  reg valid=0, wr=0;
  reg [31:0] addr=0, data=0;
  integer i, j, checks=0, waits;
  reg [31:0] expected [0:3];
  reg [31:0] addresses [0:3];
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst), .io_loaderHold(hold),
    .io_loaderCyc(cyc), .io_loaderWe(we), .io_loaderAdr(la), .io_loaderDat(ld),
    .io_loaderSel(ls), .io_loaderRdt(lr), .io_jtag_tms(1'b0),
    .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(1'b0));
  task loader_write(input [31:0] a, input [31:0] d);
    begin
      @(negedge clk); la=a; ld=d; we=1; cyc=1;
      @(posedge clk); #1;
      @(negedge clk); cyc=0; we=0;
    end
  endtask
  task loader_read(input [31:0] a, input [31:0] exp);
    begin
      @(negedge clk); la=a; we=0; cyc=1;
      @(posedge clk); #2;
      if(lr !== exp) $fatal(1,"loader read %h got %h expected %h apb_valid=%b",
        a,lr,exp,dut.system_apbCmdBus_rsp_valid);
      checks=checks+1;
      @(negedge clk); cyc=0;
    end
  endtask
  task apb_then_take;
    begin
      @(negedge clk); hold=0; valid=1; wr=0; addr=32'he0000018;
      waits=0; #1;
      while(dut.system_dataMaster_cmd_ready !== 1'b1) begin
        @(negedge clk); #1; waits=waits+1;
        if(waits>12) $fatal(1,"APB ready timeout");
      end
      @(posedge clk); #2;
      if(dut.system_dataMaster_rsp_valid !== 1'b1 ||
         dut.system_apbCmdBus_rsp_valid !== 1'b1)
        $fatal(1,"APB response not present");
      // Take over while the registered APB response is still valid.
      hold=1; valid=0; la=addresses[0]; cyc=1; we=0;
      @(posedge clk); #2;
      if(dut.system_apbCmdBus_rsp_valid !== 1'b0)
        $fatal(1,"APB response did not retire at takeover read edge");
      if(lr !== expected[0]) $fatal(1,"first takeover read got %h expected %h",lr,expected[0]);
      checks=checks+1;
      @(negedge clk); cyc=0;
    end
  endtask
  initial begin
    addresses[0]=32'h2000; addresses[1]=32'h2004;
    addresses[2]=32'h2ff8; addresses[3]=32'h2ffc;
    expected[0]=32'h12345678; expected[1]=32'hfedcba98;
    expected[2]=32'h55aa33cc; expected[3]=32'h87654321;
    force dut.system_dataMaster_cmd_valid=valid;
    force dut.system_dataMaster_cmd_payload_address=addr;
    force dut.system_dataMaster_cmd_payload_write=wr;
    force dut.system_dataMaster_cmd_payload_data=data;
    force dut.system_dataMaster_cmd_payload_mask=4'hf;
    repeat(5) @(negedge clk); rst=0;
    repeat(70) @(negedge clk);
    for(i=0;i<4;i=i+1) loader_write(addresses[i],expected[i]);
    for(j=0;j<16;j=j+1) begin
      apb_then_take;
      for(i=0;i<4;i=i+1) loader_read(addresses[i],expected[i]);
    end
    $display("PASS loader after APB checks=%0d",checks); $finish;
  end
  initial #100000 $fatal(1,"timeout");
endmodule
