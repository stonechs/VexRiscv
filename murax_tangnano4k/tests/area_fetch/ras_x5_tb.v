`timescale 1ns/1ps
module ras_x5_tb;
  reg clk=0,rst=1;
  integer good5=0,good1=0,blocked=0,checks=0;
  reg prev_stuck=0,prev_pred=0,prev_ret=0;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(1'b0),
    .io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
    .io_loaderDat(32'd0),.io_loaderSel(4'd0),.io_jtag_tms(1'b0),
    .io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(1'b0));
  always @(posedge clk) begin
    if(rst) begin prev_stuck=0; end
    else begin
      if(prev_stuck) begin
        if(dut.system_cpu.execute_AreaBranch_rasPred !== prev_pred ||
           dut.system_cpu.execute_AreaBranch_exRet !== prev_ret)
          $fatal(1,"FAIL EX prediction changed while held");
        checks=checks+1;
      end
      if(dut.system_cpu.execute_AreaBranch_rasPred &&
         !dut.system_cpu.execute_AreaBranch_exRet)
        $fatal(1,"FAIL prediction without return");
      if(dut.system_cpu.decode_arbitration_isValid &&
         dut.system_cpu.decode_arbitration_isStuck && dut.system_cpu.execute_AreaBranch_decRet) begin
        blocked=blocked+1;
        if(dut.system_cpu.AreaFetch_predictionJumpInterface_valid !== 0 ||
           dut.system_fetchRamEnable !== 0) $fatal(1,"FAIL stalled decode redirected");
      end
      if(dut.system_cpu.execute_arbitration_isFiring &&
         dut.system_cpu.execute_AreaBranch_rasPred) begin
        if(dut.system_cpu.execute_AreaBranch_rasCorrect !== 1'b1)
          $fatal(1,"FAIL incorrect expected return");
        if(dut.system_cpu.execute_INSTRUCTION[19:15]==5) good5=good5+1;
        if(dut.system_cpu.execute_INSTRUCTION[19:15]==1) good1=good1+1;
      end
      prev_stuck=dut.system_cpu.execute_arbitration_isStuck;
      prev_pred=dut.system_cpu.execute_AreaBranch_rasPred;
      prev_ret=dut.system_cpu.execute_AreaBranch_exRet;
    end
  end
  initial begin
    #1;
    dut.system_instructionRam.ram[0]=32'h040002ef; // jal x5,64
    dut.system_instructionRam.ram[1]=32'h00b00513; // addi x10,x0,11
    dut.system_instructionRam.ram[2]=32'h020000ef; // jal x1,32
    dut.system_instructionRam.ram[3]=32'h01600593; // addi x11,x0,22
    dut.system_instructionRam.ram[4]=32'h0100006f; // jump to halt
    dut.system_instructionRam.ram[17]=32'h00028067; // jalr x0,x5,0
    dut.system_instructionRam.ram[18]=32'h06300613; // wrong path
    dut.system_instructionRam.ram[16]=32'h00000013; // allow call to finish before return
    dut.system_instructionRam.ram[8]=32'h0000006f; // halt
    dut.system_instructionRam.ram[10]=32'he00001b7;
    dut.system_instructionRam.ram[11]=32'h0181a203; // APB timer read
    dut.system_instructionRam.ram[12]=32'h00008067; // jalr x0,x1,0
    repeat(5) @(negedge clk); rst=0;
    repeat(200) @(negedge clk);
    if(good5!=1 || good1!=1 || blocked==0 || checks==0 ||
       dut.system_cpu.RegFilePlugin_regFile[10] !== 11 ||
       dut.system_cpu.RegFilePlugin_regFile[11] !== 22 ||
       dut.system_cpu.RegFilePlugin_regFile[12] !== 0)
      $fatal(1,"FAIL good5=%0d good1=%0d blocked=%0d held=%0d x10=%h x11=%h x12=%h",
        good5,good1,blocked,checks,dut.system_cpu.RegFilePlugin_regFile[10],
        dut.system_cpu.RegFilePlugin_regFile[11],dut.system_cpu.RegFilePlugin_regFile[12]);
    $display("PASS x5=%0d x1=%0d blocked=%0d held=%0d",good5,good1,blocked,checks); $finish;
  end
endmodule
