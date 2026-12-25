`timescale 1ns/1ps
module ras_tb;
  reg clk=0, rst=1;
  integer good=0, bad=0, blocked=0;
  // A return held behind an APB load may compute its candidate PC,
  // but must not launch the fetch or redirect until Decode advances.
  always @(posedge clk) if(!rst && dut.system_cpu.decode_arbitration_isValid &&
      dut.system_cpu.decode_arbitration_isStuck && dut.system_cpu.execute_AreaBranch_decRet) begin
    blocked=blocked+1;
    if(dut.system_fetchRamEnable !== 1'b0 ||
       dut.system_cpu.AreaFetch_predictionJumpInterface_valid !== 1'b0)
      $fatal(1,"fetch or prediction issued during APB stall");
  end
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk),.io_asyncReset(rst),.io_loaderHold(1'b0),
    .io_loaderCyc(1'b0),.io_loaderWe(1'b0),.io_loaderAdr(32'd0),
    .io_loaderDat(32'd0),.io_loaderSel(4'd0),.io_jtag_tms(1'b0),
    .io_jtag_tdi(1'b0),.io_jtag_tck(1'b0),.io_gpioA_read(1'b0));
  always @(posedge clk) if(!rst && dut.system_cpu.execute_arbitration_isFiring &&
      dut.system_cpu.execute_AreaBranch_rasPred && dut.system_cpu.execute_AreaBranch_exRet) begin
    if(dut.system_cpu.execute_AreaBranch_rasCorrect) good=good+1;
    else if(dut.system_cpu.AreaBranch_jumpInterface_valid) bad=bad+1;
  end
  initial begin
    #1;
    dut.system_instructionRam.ram[0]=32'h008000ef; // call 8
    dut.system_instructionRam.ram[1]=32'h06300513; // wrong path
    dut.system_instructionRam.ram[2]=32'h00c08093; // modify return address to 16
    dut.system_instructionRam.ram[3]=32'h00008067; // mispredicted return
    dut.system_instructionRam.ram[4]=32'h01c000ef; // call 44
    dut.system_instructionRam.ram[5]=32'h00700613; // return destination
    dut.system_instructionRam.ram[6]=32'h0000006f; // halt loop
    dut.system_instructionRam.ram[11]=32'he00001b7; // lui x3, 0xe0000
    dut.system_instructionRam.ram[12]=32'h0181a203; // lw x4, 24(x3) reads the APB timer
    dut.system_instructionRam.ram[13]=32'h00008067; // correct return
    repeat(5) @(negedge clk); rst=0;
    repeat(150) @(negedge clk);
    if(good!=1 || bad!=1 || blocked==0 || dut.system_cpu.RegFilePlugin_regFile[10] !== 0 ||
       dut.system_cpu.RegFilePlugin_regFile[12] !== 7)
      $fatal(1,"FAIL RAS good=%0d bad=%0d x10=%h x12=%h",good,bad,
        dut.system_cpu.RegFilePlugin_regFile[10],dut.system_cpu.RegFilePlugin_regFile[12]);
    $display("PASS RAS correct=%0d recovered=%0d blocked=%0d",good,bad,blocked); $finish;
  end
endmodule
