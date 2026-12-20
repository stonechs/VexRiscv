`timescale 1ns/1ps
module address_tb;
reg clk=0, rst=1;
always #10 clk=~clk;
wire [39:0] mailbox;
MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),
 .io_loaderHold(1'b0),.io_loaderCyc(1'b0),.io_loaderWe(1'b0),
 .io_loaderAdr(32'd0),.io_loaderDat(32'd0),.io_loaderSel(4'd0),
 .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),
 .io_gpioA_read(1'b0),.io_debugMailbox(mailbox));
reg [2:0] reserved_seen=0;
always @(posedge clk) begin
 if(dut.system_apbBridge_io_apb_PSEL[0] && dut.system_apbBridge_io_apb_PENABLE) begin
  case(dut.system_apbBridge_io_apb_PADDR)
   8'hec: reserved_seen[0]=1;
   8'hd8: reserved_seen[1]=1;
   8'hac: reserved_seen[2]=1;
  endcase
  if(dut.system_apbBridge_io_apb_PADDR == 8'hec ||
     dut.system_apbBridge_io_apb_PADDR == 8'hd8 ||
     dut.system_apbBridge_io_apb_PADDR == 8'hac) begin
   if(dut.system_apbBridge_io_apb_PSLVERROR !== 1'b1 ||
      {dut.system_gpioSel,dut.system_timerSel,dut.system_mailboxSel} !== 3'b0)
    $fatal(1,"reserved decode failure");
  end
 end
end
initial begin
 #1;
 $readmemh("i0.hex",dut.system_instructionRam.ram_symbol0);
 $readmemh("i1.hex",dut.system_instructionRam.ram_symbol1);
 $readmemh("i2.hex",dut.system_instructionRam.ram_symbol2);
 $readmemh("i3.hex",dut.system_instructionRam.ram_symbol3);
 repeat(5) @(negedge clk);
 rst=0;
 wait(mailbox[39:32] != 0);
 wait(mailbox[39:32] == 2);
 if(reserved_seen !== 3'b111) $fatal(1,"reserved reads missing %b",reserved_seen);
 if(mailbox[31:0] !== 32'h80000001) $fatal(1,"address test failed %h pc=%h",mailbox,dut.io_debugPc);
 $display("PASS CPU RAM/GPIO/Timer/Mailbox and aliases, fetch alias"); $finish;
end
initial begin #1000000; $fatal(1,"timeout mailbox=%h pc=%h",mailbox,dut.io_debugPc); end
endmodule
