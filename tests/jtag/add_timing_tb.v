`timescale 1ns/1ps
module add_timing_tb;
  reg clk = 0, rst = 1;
  wire [31:0] pc;
  integer cycle = 0;
  always #10 clk = ~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_debugPc(pc), .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0),
    .io_jtag_tck(1'b0), .io_gpioA_read(32'd0)
  );
  // Initialize the four byte lanes of the inferred RAM.
  task put_word;
    input integer addr;
    input [31:0] word;
    begin
      dut.system_ram.ram_symbol0[addr] = word[7:0];
      dut.system_ram.ram_symbol1[addr] = word[15:8];
      dut.system_ram.ram_symbol2[addr] = word[23:16];
      dut.system_ram.ram_symbol3[addr] = word[31:24];
    end
  endtask
  initial begin
    if ($test$plusargs("WAVEFORM")) begin
      $dumpfile("add_timing.vcd");
      $dumpvars(1, add_timing_tb);
      $dumpvars(1, dut.system_cpu);
    end
    #1;
    put_word(0, 32'h00700093); // addi x1,x0,7
    put_word(1, 32'h00b00113); // addi x2,x0,11
    put_word(2, 32'h002081b3); // add  x3,x1,x2
    put_word(3, 32'h00218233); // add  x4,x3,x2 (dependent)
    put_word(4, 32'h0000006f); // jal x0,0
    repeat (5) @(negedge clk);
    rst = 0;
    repeat (100) @(negedge clk);
    if (dut.system_cpu.RegFilePlugin_regFile[3] !== 32'd18 ||
        dut.system_cpu.RegFilePlugin_regFile[4] !== 32'd29)
      $fatal(1, "ADD result mismatch");
    $display("PASS x3=18 x4=29");
    $finish;
  end
  always @(posedge clk) begin
    if (!rst) begin
      cycle = cycle + 1;
      if (dut.system_cpu.execute_arbitration_isValid &&
          (dut.system_cpu.execute_INSTRUCTION == 32'h002081b3 ||
           dut.system_cpu.execute_INSTRUCTION == 32'h00218233))
        $display("C%0d ADD execute: src1=%0d src2=%0d result=%0d",
          cycle, dut.system_cpu.execute_SRC1, dut.system_cpu.execute_SRC2,
          dut.system_cpu.execute_SRC_ADD_SUB);
      $display("C%0d D=%b:%08h E=%b:%08h M=%b:%08h W=%b:%08h Dstall=%b RFaddr=%0d,%0d RFdata=%08h,%08h WB=%b:x%0d=%08h",
        cycle,
        dut.system_cpu.decode_arbitration_isValid, dut.system_cpu.decode_INSTRUCTION,
        dut.system_cpu.execute_arbitration_isValid, dut.system_cpu.execute_INSTRUCTION,
        dut.system_cpu.memory_arbitration_isValid, dut.system_cpu.memory_INSTRUCTION,
        dut.system_cpu.writeBack_arbitration_isValid, dut.system_cpu.writeBack_INSTRUCTION,
        dut.system_cpu.decode_arbitration_isStuck,
        dut.system_cpu.decode_RegFilePlugin_regFileReadAddress1,
        dut.system_cpu.decode_RegFilePlugin_regFileReadAddress2,
        dut.system_cpu.RegFilePlugin_regFile_spinal_port0,
        dut.system_cpu.RegFilePlugin_regFile_spinal_port1,
        dut.system_cpu.lastStageRegFileWrite_valid,
        dut.system_cpu.lastStageRegFileWrite_payload_address,
        dut.system_cpu.lastStageRegFileWrite_payload_data);
    end
  end
endmodule
