`timescale 1ns/1ps
module load_timing_tb;
  reg clk=0, rst=1;
  integer cycle=0;
  always #10 clk=~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0)
  );
  task put_word;
    input integer addr;
    input [31:0] word;
    begin
      dut.system_ram.ram_symbol0[addr]=word[7:0];
      dut.system_ram.ram_symbol1[addr]=word[15:8];
      dut.system_ram.ram_symbol2[addr]=word[23:16];
      dut.system_ram.ram_symbol3[addr]=word[31:24];
    end
  endtask
  initial begin
    if ($test$plusargs("WAVEFORM")) begin
      $dumpfile("load_timing.vcd");
      $dumpvars(1, load_timing_tb);
      $dumpvars(1, dut.system_cpu);
    end
    #1;
    put_word(0,32'h00000097); // auipc x1,0
    put_word(1,32'h0400a103); // lw x2,64(x1)
    put_word(2,32'h002101b3); // add x3,x2,x2
    put_word(3,32'h0440a203); // lw x4,68(x1)
    put_word(4,32'h0480a283); // lw x5,72(x1)
    put_word(5,32'h0000006f); // jal x0,0
    put_word(16,32'd21); put_word(17,32'd33); put_word(18,32'd44);
    repeat(5) @(negedge clk);
    rst=0;
    repeat(120) @(negedge clk);
    if (dut.system_cpu.RegFilePlugin_regFile[2] !== 21 ||
        dut.system_cpu.RegFilePlugin_regFile[3] !== 42 ||
        dut.system_cpu.RegFilePlugin_regFile[4] !== 33 ||
        dut.system_cpu.RegFilePlugin_regFile[5] !== 44)
      $fatal(1,"Load result mismatch");
    $display("PASS loads and dependent add");
    $finish;
  end
  always @(posedge clk) if (!rst) begin
    cycle=cycle+1;
    if (cycle >= 65 && cycle <= 100)
      $display("C%0d D=%b:%08h E=%b:%08h stall=%b/%b IF=%b/%b Dcmd=%b/%b:%08h RAM=%b:%08h rsp=%b:%08h Drsp=%b WB=%b:x%0d=%0d",
        cycle, dut.system_cpu.decode_arbitration_isValid, dut.system_cpu.decode_INSTRUCTION,
        dut.system_cpu.execute_arbitration_isValid, dut.system_cpu.execute_INSTRUCTION,
        dut.system_cpu.decode_arbitration_isStuck, dut.system_cpu.execute_arbitration_isStuck,
        dut.system_cpu_iBus_cmd_valid, dut.system_mainBusArbiter_io_iBus_cmd_ready,
        dut.system_cpu_dBus_cmd_valid, dut.system_cpu.dBus_cmd_ready,
        dut.system_cpu_dBus_cmd_payload_address, dut.system_ram_io_bus_cmd_valid,
        dut.system_ram_io_bus_cmd_payload_address, dut.system_ram_io_bus_rsp_valid,
        dut.system_ram_io_bus_rsp_payload_data, dut.system_mainBusArbiter_io_dBus_rsp_ready,
        dut.system_cpu.lastStageRegFileWrite_valid,
        dut.system_cpu.lastStageRegFileWrite_payload_address,
        dut.system_cpu.lastStageRegFileWrite_payload_data);
  end
endmodule
