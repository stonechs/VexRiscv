`timescale 1ns/1ps
// Inject the EX instruction and operands. Leave address, mask, store lane
// replication and both loader mux levels connected to the physical RAM.
module store_regression;
  GSR GSR(.GSRI(1'b1));
  reg clk=0,rst=1,hold=1,cyc=0,we=0;
  reg [31:0] addr=0,dat=0,insn=0,base=0,operand=0;
  reg [3:0] sel=15;
  wire [31:0] rdt;
  reg [31:0] expected, randword;
  integer i, width, lane, b, count=0, seed=1234;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(hold),
    .io_loaderCyc(cyc),.io_loaderWe(we),.io_loaderAdr(addr),.io_loaderDat(dat),
    .io_loaderSel(sel),.io_loaderRdt(rdt),.io_jtag_tck(1'b0),.io_jtag_tdi(1'b0),
    .io_jtag_tms(1'b0),.io_gpioA_read(1'b0));
  task loader(input bit wr,input [31:0] value,input [3:0] mask);
    begin
      @(negedge clk); hold=1;cyc=1;we=wr;addr='h2ffc;dat=value;sel=mask;
      @(posedge clk); #2;
      if(!wr && rdt!==expected) $fatal(1,"read got %h expected %h",rdt,expected);
      count=count+1;
    end
  endtask
  initial begin
    force dut.system_cpu.execute_INSTRUCTION=insn;
    force dut.system_cpu.execute_RS1=base;
    force dut.system_cpu.execute_RS2=operand;
    force dut.system_cpu_dBus_cmd_valid=1'b1;
    repeat(8) @(posedge clk);
    @(negedge clk); rst=0;
    expected=32'h12345678; loader(1,expected,15); loader(0,0,15);
    for(i=0;i<300;i=i+1) begin
      width=i%3;
      case(width)
        0: lane=(i/3)%4;
        1: lane=((i/3)%2)*2;
        2: lane=0;
      endcase
      @(negedge clk); hold=0;cyc=0;
      insn=32'h00008023 | (width<<12);
      base=32'h2ffc+lane;
      operand=$random(seed);
      #2;
      if(dut.system_cpu_dBus_cmd_payload_address!==base ||
         dut.system_cpu_dBus_cmd_payload_wr!==1'b1 ||
         dut.system_ramBus_cmd_payload_mask!==(((width==0?1:width==1?3:15)<<lane)&15))
        $fatal(1,"bad store decode i=%0d address=%h mask=%h",i,dut.system_cpu_dBus_cmd_payload_address,dut.system_ramBus_cmd_payload_mask);
      for(b=0;b<(1<<width);b=b+1) expected[(lane+b)*8+:8]=operand[b*8+:8];
      @(posedge clk); #2; count=count+1;
      loader(0,0,15);
      randword=$random(seed); sel=$random(seed);
      for(b=0;b<4;b=b+1) if(sel[b]) expected[b*8+:8]=randword[b*8+:8];
      loader(1,randword,sel); loader(0,0,15);
    end
    $display("PASS actual decoded stores=300 loader_and_store_checks=%0d",count);
    $finish;
  end
  initial #1000000 $fatal(1,"timeout");
endmodule
