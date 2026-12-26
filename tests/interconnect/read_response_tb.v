`timescale 1ns/1ps
// Drive the CPU side of the interconnect. Change the request at every
// available edge and keep APB requests stable during the setup cycle.
module read_response_tb;
  reg clk=0, rst=1, hold=1, cyc=0, valid=0, wr=0;
  reg [31:0] addr=0, data=0;
  integer i, checks=0;
`ifdef FAZY_RF_PORTS
  GSR GSR(.GSRI(1'b1));
`endif
`ifdef FAZY_STORE_FACTOR
  wire [15:0] highWord = data[31:16];
`endif
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(1'b0),
    .io_loaderAdr(32'h2000), .io_loaderDat(32'd0), .io_loaderSel(4'hf),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(1'b0));

  task beat(input [31:0] a, input w, input [31:0] d, input ready,
            input [31:0] expected);
    begin
      addr=a; wr=w; data=d;
      #2;
      if (dut.system_dataMaster_cmd_ready !== ready)
        $fatal(1,"ready mismatch addr=%h step=%d", a, checks);
      @(posedge clk); #2;
      if (dut.system_dataMaster_rsp_valid !== (valid && ready && !w))
        $fatal(1,"response mismatch addr=%h step=%d", a, checks);
      if (valid && ready && !w && dut.system_dataMaster_rsp_payload_data !== expected)
        $fatal(1,"data mismatch addr=%h got=%h expected=%h", a, dut.system_dataMaster_rsp_payload_data, expected);
      checks=checks+1;
      @(negedge clk);
    end
  endtask

  initial begin
    force dut.system_dataMaster_cmd_valid = valid;
    force dut.system_dataMaster_cmd_payload_address = addr;
    force dut.system_dataMaster_cmd_payload_write = wr;
    force dut.system_dataMaster_cmd_payload_data = data;
    force dut.system_dataMaster_cmd_payload_mask = 4'hf;
`ifdef FAZY_STORE_FACTOR
    force dut.system_cpu_storeSource = highWord;
    force dut.system_cpu_dBus_cmd_payload_size = 2'b10;
`endif
    force dut.system_timer_io_cycleCount = 32'ha55a3cc3;
    repeat(6) @(negedge clk);
    rst=0; hold=0;
    repeat(75) @(negedge clk);
    valid=1;
    beat('h2000,1,'h12345678,1,0);
    beat('h2004,1,'hfedcba98,1,0);
    beat('h2000,0,0,1,'h12345678);
    beat('h2004,0,0,1,'hfedcba98);
`ifdef FAZY_NO_BOUNDS
    beat('h1000,0,0,1,'h12345678);
    beat('h3000,1,'h12345678,1,0);
    beat('h2000,0,0,1,'h12345678);
`else
    beat('h1000,0,0,1,'hfedcba98);
`endif
    beat('hf0000004,1,1,0,0);
    beat('hf0000004,1,1,1,0);
    for(i=0;i<32;i=i+1) begin
      beat('he0000018,0,0,0,0);
      beat('he0000018,0,0,1,'ha55a3cc3);
      beat('h2000,0,0,1,'h12345678);
      beat('hf0000004,0,0,0,0);
      beat('hf0000004,0,0,1,1);
      beat('hd0000018,0,0,0,0);
      beat('hd0000018,0,0,1,0);
      beat('he0000000,0,0,0,0);
      beat('he0000000,0,0,1,0);
      beat('h2004,0,0,1,'hfedcba98);
    end
    hold=1; cyc=1; rst=1;
    repeat(5) beat('h2000,0,0,0,0);
    $display("PASS interconnect checks=%0d",checks);
    $finish;
  end
  initial #50000 $fatal(1,"timeout");
endmodule
