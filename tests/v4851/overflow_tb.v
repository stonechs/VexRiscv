`timescale 1ns/1ps
module overflow_tb;
  GSR GSR(1'b1);
  reg clk=0;
  reg [31:0] a,b,insn;
  reg fire;
  wire overflow;
  integer i,j,k,n=0, seed=4851;
  reg [31:0] edges[0:11];
  reg expected;
  reg [31:0] rhs;
  reg [32:0] result;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(1'b0),
    .io_loaderHold(1'b0),.io_loaderCyc(1'b0),.io_loaderWe(1'b0),
    .io_loaderAdr(32'd0),.io_loaderDat(32'd0),.io_loaderSel(4'd0),
    .io_jtag_tms(1'b0),.io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0),.io_arithmeticOverflow(overflow));
  task test(input [31:0] opcode, input [31:0] x, input [31:0] y,
            input active, input integer operation);
    begin
      insn=opcode; a=x; b=y; fire=active;
      rhs=(operation==1) ? {{20{opcode[31]}},opcode[31:20]} : y;
      if (operation==2) begin
        result={1'b0,x}-{1'b0,rhs};
        expected=active && (x[31]!=rhs[31]) && (result[31]!=x[31]);
      end else begin
        result={1'b0,x}+{1'b0,rhs};
        expected=active && (x[31]==rhs[31]) && (result[31]!=x[31]);
      end
      if (operation==3) expected=0;
      #2;
      if (overflow !== expected)
        $fatal(1,"insn=%h a=%h b=%h fire=%b got=%b expected=%b",insn,a,b,fire,overflow,expected);
      n=n+1;
    end
  endtask
  initial begin
    edges[0]=0; edges[1]=1; edges[2]=2; edges[3]=32'h7fffffff;
    edges[4]=32'h80000000; edges[5]=32'h80000001; edges[6]=32'hffffffff;
    edges[7]=32'hfffffffe; edges[8]=32'h40000000; edges[9]=32'hc0000000;
    edges[10]=32'h7ffffffe; edges[11]=32'h000007ff;
    force dut.system_cpu.execute_INSTRUCTION=insn;
    force dut.system_cpu.execute_RS1=a;
    force dut.system_cpu.execute_RS2=b;
    force dut.system_cpu.execute_IS_CSR=1'b0;
    force dut.system_cpu.execute_arbitration_isFiring=fire;
    force dut.system_cpu.execute_arbitration_isValid=1'b1;
    force dut.system_cpu.memory_MEMORY_ENABLE=1'b0;
    for(i=0;i<12;i=i+1) for(j=0;j<12;j=j+1) begin
      test(32'h002081b3,edges[i],edges[j],1,0);
      test(32'h402081b3,edges[i],edges[j],1,2);
      test({edges[j][11:0],20'h08193},edges[i],edges[j],1,1);
      test(32'h002081b3,edges[i],edges[j],0,0);
      test(32'h0020c1b3,edges[i],edges[j],1,3);
      test(32'h022081b3,edges[i],edges[j],1,3);
    end
    for(i=0;i<2048;i=i+1) begin
      test(32'h002081b3,$random(seed),$random(seed),1,0);
      test(32'h402081b3,$random(seed),$random(seed),1,2);
      test({$random(seed),20'h08193},$random(seed),$random(seed),1,1);
    end
    $display("PASS overflow checks=%0d",n); $finish;
  end
endmodule
