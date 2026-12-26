`timescale 1ns/1ps
module load_forward_tb;
  reg clk=0;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0),
               .resetCtrl_mainClkReset(1'b0));
  reg [31:0] ins,word,ordinary,expected,shifted;
  reg [1:0] lane;
  reg load;
  integer i,j,k,seed,n;
  initial begin
    force dut.memory_MEMORY_ENABLE=load;
    force dut.memory_INSTRUCTION=ins;
    force dut.memory_MEMORY_READ_DATA=word;
    // Feed ADDI x1,x1,0 through EX. Forcing the MEM operand directly
    // would bypass the sign extension in the registered DSP word mux.
    force dut.execute_INSTRUCTION=32'h00008093;
    force dut.execute_RS1=ordinary;
    force dut.execute_arbitration_isValid=1'b1;
    force dut.memory_arbitration_isStuck=1'b0;
    force dut.memory_MEMORY_ADDRESS_LOW=lane;
    n=0; seed=4842;
    for (i=0;i<1024;i=i+1) begin
      word=$random(seed);
      word[31]=i[3];word[23]=i[2];word[15]=i[1];word[7]=i[0];
      ordinary=$random(seed);
      #2; clk=1; #2; clk=0; #2;
      for (j=0;j<4;j=j+1) for (k=0;k<6;k=k+1) begin
        lane=j; shifted=word>>(8*j); load=1;
        case(k)
        0: begin ins='h03;expected={{24{shifted[7]}},shifted[7:0]}; end
        1: begin ins='h4003;expected={24'd0,shifted[7:0]}; end
        2: begin ins='h1003;expected={{16{shifted[15]}},shifted[15:0]}; end
        3: begin ins='h5003;expected={16'd0,shifted[15:0]}; end
        4: begin ins='h2003;expected=word; end
        5: begin ins=$random(seed);load=0;expected=ordinary; end
        endcase
        if(k<2 || ((k==2 || k==3) && !lane[0]) || (k==4 && j==0) || k==5) begin
          #1;
          if(dut.lastStageRegFileWrite_payload_data!==expected) $fatal(1,"ins=%h lane=%h word=%h got=%h expected=%h",ins,lane,word,dut.lastStageRegFileWrite_payload_data,expected);
          n=n+1;
        end
      end
    end
    $display("PASS Load and ordinary writeback checks=%0d",n);
    $finish;
  end
endmodule
