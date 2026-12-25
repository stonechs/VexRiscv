`timescale 1ns/1ps
module pc_carry_tb;
  reg [12:0] pb, pd, cb, cd;
  reg sel; reg [31:0] wd, wb, wc;
  integer a,b,c,d,k,n,carry_p,carry_c,seed;
  reg [12:0] ep,ec;
  VexRiscv dut();
  function [6:0] high(input integer x);
    case(x) 0:high=0; 1:high=1; 2:high=126; 3:high=127; endcase
  endfunction
  task check;
    begin
      wd={19'd0,pd}; wb={19'd0,cb}; wc={19'd0,cd}; #1;
      ep=(pb+pd) & 13'h1ffc; ec=(cb+cd) & 13'h1ffc;
      if (dut.AreaFetch_sum !== (sel ? ec : ep)) begin
        $display("FAIL sel=%d pb=%h pd=%h cb=%h cd=%h got=%h expected=%h",sel,pb,pd,cb,cd,dut.AreaFetch_sum,(sel ? ec : ep));
        $fatal(1,"shared high sum");
      end
      n=n+1;
    end
  endtask
  initial begin
    force dut.AreaFetch_predictedBase=pb;
    force dut.AreaFetch_delta=wd;
    force dut.AreaFetch_targetBase=wb;
    force dut.AreaFetch_offset=wc;
    force dut.AreaBranch_jumpInterface_valid=sel;
    n=0; seed=4839;
    // Sweep both low adders independently across all operand pairs.
    for(a=0;a<64;a=a+1) for(b=0;b<64;b=b+1) begin
      pb={7'd127,a[5:0]}; pd={7'd0,b[5:0]};
      cb={7'd126,b[5:0]}; cd={7'd1,a[5:0]};
      sel=0; check; sel=1; check;
    end
    // High boundary values and all four independent low carry combinations.
    for(a=0;a<4;a=a+1) for(b=0;b<4;b=b+1)
    for(c=0;c<4;c=c+1) for(d=0;d<4;d=d+1)
    for(carry_p=0;carry_p<2;carry_p=carry_p+1)
    for(carry_c=0;carry_c<2;carry_c=carry_c+1) begin
      pb=(high(a)<<6) | (carry_p ? 1 : 63);
      pd=(high(b)<<6) | (carry_p ? 63 : 0);
      cb=(high(c)<<6) | (carry_c ? 1 : 63);
      cd=(high(d)<<6) | (carry_c ? 63 : 0);
      sel=0; check; sel=1; check;
    end
    // Random full 13-bit address sums, including wraps at 0x1fff.
    for(k=0;k<20000;k=k+1) begin
      pb=$random(seed); pd=$random(seed); cb=$random(seed); cd=$random(seed);
      sel=0; check; sel=1; check;
    end
    pb=13'h1fff;pd=1;cb=13'h1fff;cd=1;
    sel=0;check;sel=1;check;
    $display("PASS shared PC carry checks=%0d",n); $finish;
  end
endmodule
