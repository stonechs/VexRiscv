`timescale 1ns/1ps
module serial_bus_hits_tb;
  reg [31:0] addr;
  reg [1:0] expected;
  integer i;
  MuraxJtag dut(.io_mainClk(1'b0), .io_asyncReset(1'b1),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(32'd0));
  task check_addr(input [31:0] a);
    begin
      addr = a;
      #1;
      expected = {(a[31:20] == 12'hf00), (a[31:12] == 20'h80002)};
      if ({dut.system_mainBusDecoder_logic_hits_1, dut.system_mainBusDecoder_logic_hits_0} !== expected)
        $fatal(1, "address %h hit mismatch", a);
    end
  endtask
  initial begin
    force dut.system_dataMaster_cmd_payload_address = addr;
    check_addr(32'h80001fff); check_addr(32'h80002000);
    check_addr(32'h80002fff); check_addr(32'h80003000);
    check_addr(32'hefffffff); check_addr(32'hf0000000);
    check_addr(32'hf00fffff); check_addr(32'hf0100000);
    for (i=0; i<10000; i=i+1) begin
      case (i%4)
        0: check_addr(32'h80002000 | ($random & 4095));
        1: check_addr(32'hf0000000 | ($random & 32'hfffff));
        default: check_addr($random);
      endcase
    end
    $display("PASS serial_bus_hits_tb 10008 addresses");
    $finish;
  end
endmodule
