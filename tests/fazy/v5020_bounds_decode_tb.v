// Enumerate the entire reduced address decode. Drive APB separately from
// the command side so bridge timing cannot hide an unintended device select.
`timescale 1ns/1ps
module bounds_decode_tb #(parameter CHECKED=0);
  GSR GSR(.GSRI(1'b1));
  reg [31:0] addr;
  reg [7:0] offset;
  reg hold;
  reg ram, mmio, gpio, timer;
  integer i, j, k, checks=0;
  MuraxJtag dut(.io_mainClk(1'b0),.io_asyncReset(1'b1),.io_loaderHold(hold),
    .io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
    .io_loaderDat(32'd0),.io_loaderSel(4'hf),.io_jtag_tck(1'b0),
    .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_gpioA_read(1'b0));
  initial begin
    force dut.system_dataMaster_cmd_valid=1'b1;
    force dut.system_dataMaster_cmd_payload_address=addr;
    for(k=0;k<2;k=k+1) for(i=0;i<16;i=i+1) for(j=0;j<4;j=j+1) begin
      hold=k; addr=(i<<28) | (j<<12); #2;
      ram=!hold && i<8 && (!CHECKED || j==2);
      mmio=!hold && (CHECKED ? i>=13 : i>=8);
      if({dut.system_cpuRamBus_cmd_valid,dut.system_apbCmdBus_cmd_valid}!=={ram,mmio})
        $fatal(1,"RAM/MMIO selection addr=%h hold=%b",addr,hold);
      checks=checks+1;
    end
    force dut.system_apbBridge_io_apb_PSEL=1'b1;
    force dut.system_apbBridge_io_apb_PADDR=offset;
    force dut.system_apbBridge_io_apb_PENABLE=1'b0;
    for(i=0;i<8;i=i+1) for(j=0;j<8;j=j+1) begin
      offset=(i<<5) | (j<<2); #2;
      gpio=i==7 && (!CHECKED || j<3);
      timer=i==6 && (!CHECKED || j==0 || j==6);
      if(dut.system_gpioACtrl_io_apb_PSEL[0]!==gpio ||
         dut.system_timer_io_apb_PSEL[0]!==timer ||
         dut.system_apbBridge_io_apb_PSLVERROR!==(CHECKED && !(gpio || timer)))
        $fatal(1,"APB selection offset=%h",offset);
      checks=checks+1;
    end
    $display("PASS decoder BoundsCheck=%0d checks=%0d",CHECKED,checks);
    $finish;
  end
endmodule
