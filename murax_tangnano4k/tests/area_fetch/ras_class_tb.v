`timescale 1ns/1ps
module ras_class_tb;
  reg [31:0] inst;
  integer op,rd,rs,im,f,n=0;
  reg expected;
  MuraxJtag dut(.io_mainClk(1'b0),.io_asyncReset(1'b1),.io_loaderHold(1'b0),
    .io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
    .io_loaderDat(32'd0),.io_loaderSel(4'd0),.io_jtag_tms(1'b0),
    .io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(1'b0));
  initial begin
    force dut.system_cpu.decode_INSTRUCTION=inst;
    for(op=0;op<128;op=op+1)
    for(rd=0;rd<32;rd=rd+1)
    for(rs=0;rs<32;rs=rs+1)
    for(im=0;im<3;im=im+1)
    for(f=0;f<2;f=f+1) begin
      inst={im==0 ? 12'h000 : im==1 ? 12'h001 : 12'hfff,
            rs[4:0],f[2:0],rd[4:0],op[6:0]};
      expected=op==103 && rd==0 && (rs==1 || rs==5) && im==0;
      #1;
      if(dut.system_cpu.execute_AreaBranch_decRet !== expected)
        $fatal(1,"FAIL return classification inst=%h expected=%b",inst,expected);
      n=n+1;
    end
    $display("PASS return classification cases=%0d",n); $finish;
  end
endmodule
