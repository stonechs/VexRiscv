`timescale 1ns/1ps
module route_tb;
  GSR GSR(1'b1);
  reg clk=0, hold=1, valid=0, wr=0;
  reg [31:0] addr=0, data=0;
  reg [3:0] mask=15;
  wire [0:0] gpio, oe;
  integer i,n=0,waits;
  reg [31:0] got;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(1'b0),
    .io_loaderHold(hold),.io_loaderCyc(1'b0),.io_loaderWe(1'b0),
    .io_loaderAdr(32'd0),.io_loaderDat(32'd0),.io_loaderSel(4'd0),
    .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),
    .io_gpioA_read(1'b1),.io_gpioA_write(gpio),.io_gpioA_writeEnable(oe));
  task transact(input [31:0] a, input w, input [31:0] d, input [3:0] m);
    begin
      @(negedge clk); addr=a; wr=w; data=d; mask=m; valid=1;
      waits=0; #1;
      while(dut.system_dataMaster_cmd_ready !== 1'b1) begin
        @(negedge clk); #1; waits=waits+1;
        if(waits>8) $fatal(1,"ready timeout %h",a);
      end
      @(posedge clk); #2;
      if(!w) begin
        if(dut.system_dataMaster_rsp_valid !== 1'b1) $fatal(1,"missing response %h",a);
        got=dut.system_dataMaster_rsp_payload_data;
      end
      @(negedge clk); valid=0; n=n+1;
    end
  endtask
  task readcheck(input [31:0] a, input [31:0] exp);
    begin
      transact(a,0,0,15);
      if(got !== exp) $fatal(1,"addr=%h got=%h exp=%h",a,got,exp);
    end
  endtask
  initial begin
    force dut.system_dataMaster_cmd_valid=valid;
    force dut.system_dataMaster_cmd_payload_address=addr;
    force dut.system_dataMaster_cmd_payload_write=wr;
    force dut.system_dataMaster_cmd_payload_data=data;
    force dut.system_dataMaster_cmd_payload_mask=mask;
    repeat(70) @(negedge clk);
    valid=1; #1;
    if(dut.system_dataMaster_cmd_ready !== 0) $fatal(1,"loader hold did not block");
    valid=0; hold=0;
`ifdef TARGET_RAM
    // High bits do not select a slave. Every address aliases by RAM word index.
    transact(32'h00000100,1,32'h12345678,15);
    readcheck(32'hfffff100,32'h12345678);
    transact(32'hf0000100,1,32'habcdabcd,4'b0101);
    readcheck(32'h80002100,32'h12cd56cd);
    for(i=0;i<128;i=i+1) begin
      transact(32'h40000000+(i<<2),1,32'hcafe0000+i,15);
      readcheck(32'hf0002000+(i<<2),32'hcafe0000+i);
    end
`elsif TARGET_GPIO
    // GPIO direction and output, through aliases outside the normal APB window.
    transact(32'h00000008,1,1,15);
    transact(32'h12340004,1,1,15);
    repeat(3) @(negedge clk);
    if(gpio !== 1 || oe !== 1) $fatal(1,"GPIO write gpio=%b oe=%b",gpio,oe);
    readcheck(32'h90000000,1);
    for(i=0;i<64;i=i+1) begin
      readcheck((i<<12)|32'h0000001c,0);
    end
    transact(32'h80000004,1,0,15);
    repeat(3) @(negedge clk);
    if(gpio !== 0) $fatal(1,"GPIO clear");
`elsif TARGET_TIMER
    force dut.system_timer_io_cycleCount=32'h89abcdef;
    for(i=0;i<64;i=i+1) begin
      readcheck((i<<12)|32'h18,32'h89abcdef);
      readcheck((i<<12)|32'h1c,0);
    end
`else
    $fatal(1,"select target");
`endif
    $display("PASS fixed route transactions=%0d",n); $finish;
  end
  initial #1000000 $fatal(1,"timeout");
endmodule
