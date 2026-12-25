`timescale 1ns/1ps
module branch_compare_tb;
  reg clk=0, rst=1;
  reg [31:0] a,b,insn;
  reg unsigned_cmp, expected;
  integer i,k;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(1'b0));
  task check_pair(input [31:0] x, input [31:0] y);
    begin
      a=x; b=y;
      for(k=0;k<6;k=k+1) begin
        unsigned_cmp=(k>=4);
        case(k)
          0: begin insn=32'h00000063; expected=a==b; end
          1: begin insn=32'h00001063; expected=a!=b; end
          2: begin insn=32'h00004063; expected=$signed(a)<$signed(b); end
          3: begin insn=32'h00005063; expected=!($signed(a)<$signed(b)); end
          4: begin insn=32'h00006063; expected=a<b; end
          5: begin insn=32'h00007063; expected=!(a<b); end
        endcase
        #1;
        if(dut.system_cpu.execute_AreaBranch_taken !== expected)
          $fatal(1,"FAIL a=%h b=%h op=%d got=%b expected=%b",a,b,k,dut.system_cpu.execute_AreaBranch_taken,expected);
      end
    end
  endtask
  initial begin
    force dut.system_cpu.execute_RS1=a;
    force dut.system_cpu.execute_RS2=b;
    force dut.system_cpu.execute_SRC1=a;
    force dut.system_cpu.execute_SRC2=b;
    force dut.system_cpu.execute_SRC_LESS_UNSIGNED=unsigned_cmp;
    force dut.system_cpu.execute_SRC_USE_SUB_LESS=1'b1;
    force dut.system_cpu.execute_SRC2_FORCE_ZERO=1'b0;
    force dut.system_cpu.execute_INSTRUCTION=insn;
    force dut.system_cpu.execute_BRANCH_CTRL=2'd1;
    check_pair(0,0); check_pair(32'h80000000,32'h7fffffff);
    check_pair(32'hffffffff,0); check_pair(0,32'hffffffff);
    for(i=0;i<32;i=i+1) begin
      check_pair(32'hffffffff,32'hffffffff ^ (32'b1<<i));
      check_pair(32'b1<<i,0);
    end
    for(i=0;i<10000;i=i+1) check_pair($random,$random);
    $display("PASS branch comparisons: 60408 cases");
    $finish;
  end
endmodule
