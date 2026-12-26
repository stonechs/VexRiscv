`timescale 1ns/1ps
// Alternate IRAM/DRAM without idle cycles. Check native output clear,
// data retention, delayed capture and both sources of the store port.
module loader_bus_tb;
  GSR GSR(.GSRI(1'b1));
  reg clk=0, rst=1, hold=1, cyc=0, we=0, valid=0;
  reg [31:0] addr=0, data=0, cpu=0, cpuAddr=0;
  reg [3:0] sel=15, mask=15;
  wire [31:0] rdt;
`ifdef FAZY_STORE_FACTOR
  wire [15:0] highWord=cpu[31:16];
`endif
  integer i,j,checks=0;
  reg [31:0] refword, pat;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(hold),
    .io_loaderCyc(cyc),.io_loaderWe(we),.io_loaderAdr(addr),.io_loaderDat(data),
    .io_loaderSel(sel),.io_loaderRdt(rdt),.io_jtag_tck(1'b0),.io_jtag_tdi(1'b0),
    .io_jtag_tms(1'b0),.io_gpioA_read(1'b0));
  task transfer(input [31:0] a,input w,input [31:0] value);
    begin
      @(negedge clk); addr=a; data=value; cyc=1; we=w;
      @(posedge clk); #2;
      if (!w && rdt !== value) $fatal(1,"loader %h got %h want %h",a,rdt,value);
      if (a<8192 && dut.system_ramBus_rsp_payload_data !== 0) $fatal(1,"DRAM not cleared");
      if (a>=8192 && dut.system_instructionRam_io_loaderRead !== 0) $fatal(1,"IRAM not cleared");
      checks=checks+1;
    end
  endtask
  initial begin
    force dut.system_dataMaster_cmd_valid=valid;
    force dut.system_dataMaster_cmd_payload_address=cpuAddr;
    force dut.system_dataMaster_cmd_payload_write=1;
    force dut.system_dataMaster_cmd_payload_mask=mask;
    force dut.system_dataMaster_cmd_payload_data=cpu;
`ifdef FAZY_STORE_FACTOR
    // Arbitrary mask injection uses independent lanes, like an SW.
    force dut.system_cpu_storeSource=highWord;
    force dut.system_cpu_dBus_cmd_payload_size=2'b10;
`endif
    repeat(8) @(posedge clk);
    transfer(0,0,32'hf00002b7);
    transfer(36,0,32'hfedff06f);
    for(i=0;i<128;i=i+1) begin
      pat=$random;
      transfer(32'h1ffc-i*4,1,pat);
      transfer(32'h2000+i*4,1,~pat);
      transfer(32'h1ffc-i*4,0,pat);
      transfer(32'h2000+i*4,0,~pat);
      @(negedge clk); cyc=0; addr=0;
      repeat(3) @(posedge clk);
      #2; if(rdt!==~pat) $fatal(1,"lost delayed capture");
    end
    refword=32'h12345678;
    transfer('h2ffc,1,refword);
    for(i=0;i<16;i=i+1) begin
      @(negedge clk); cyc=0; hold=0; valid=1; mask=i; cpu=$random; data=~cpu; cpuAddr='h2ffc;
      for(j=0;j<4;j=j+1) if(mask[j]) refword[j*8+:8]=cpu[j*8+:8];
      @(posedge clk); #2;
      if(dut.system_ramBus_cmd_payload_data!==cpu) $fatal(1,"CPU store selection");
      hold=1; valid=0;
      transfer('h2ffc,0,refword);
      sel=i; pat=$random;
      for(j=0;j<4;j=j+1) if(sel[j]) refword[j*8+:8]=pat[j*8+:8];
      transfer('h2ffc,1,pat);
      sel=15; transfer('h2ffc,0,refword);
    end
    @(negedge clk); addr='h3000; we=1; data=0;
    @(posedge clk); #2;
`ifdef FAZY_NO_BOUNDS
    if(!dut.system_ramBus_cmd_valid || dut.system_instructionRam_io_loaderEnable)
      $fatal(1,"unchecked 0x3000 did not select DRAM");
    transfer('h2000,0,0);
    @(negedge clk); addr='h4000; we=1; data=32'hcafed00d;
    @(posedge clk); #2;
    transfer(0,0,32'hcafed00d);
`else
    if(dut.system_ramBus_cmd_valid || dut.system_instructionRam_io_loaderEnable)
      $fatal(1,"out-of-range loader accepted");
`endif
    transfer('h2ffc,0,refword);
    $display("PASS loader bus transfers=%0d",checks); $finish;
  end
  initial #100000 $fatal(1,"timeout");
endmodule
