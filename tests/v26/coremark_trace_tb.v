`timescale 1ns/1ps
module murax_coremark_trace_tb;
  reg clk = 0, rst = 1, hold_soc = 1, cyc = 0;
  reg [31:0] adr = 0, dat = 0;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  wire [39:0] mailbox;
  integer i, wall_cycles = 0;
  always #10 clk = ~clk;
  always @(posedge clk) if (!rst) wall_cycles = wall_cycles + 1;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold_soc), .io_loaderCyc(cyc), .io_loaderWe(1'b1),
    .io_loaderAdr(adr), .io_loaderDat(dat), .io_loaderSel(4'hf),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0), .io_debugMailbox(mailbox)
  );
  initial begin
    #1;
    $readmemh("i0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("i1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("i2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("i3.hex", dut.system_instructionRam.ram_symbol3);
    $readmemh("d0.hex", d0); $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2); $readmemh("d3.hex", d3);
    for (i = 0; i < 1024; i = i + 1) begin
      @(negedge clk); cyc = 1; adr = 32'h2000 + 4*i;
      dat = {d3[i], d2[i], d1[i], d0[i]};
    end
    @(negedge clk); cyc = 0; hold_soc = 0;
    repeat (5) @(negedge clk); rst = 0;
    wait (mailbox[39:32] != 0);
    if (mailbox[31:30] !== 2'b10 || mailbox[29:0] == 0 || mailbox[29:0] > wall_cycles)
      $fatal(1, "Benchmark failed: %h", mailbox);
    $display("PASS benchmark cycles=%0d", mailbox[29:0]);
    $finish;
  end
  initial begin
    #2000000000;
    $fatal(1, "Benchmark timeout: %h", mailbox);
  end

  integer trace_fd, trace_cycle = 0, timer_reads = 0;
  reg trace_active = 0;
  wire timer_read = dut.system_cpu_dBus_cmd_valid &&
                    dut.system_dataMaster_cmd_ready &&
                    !dut.system_cpu_dBus_cmd_payload_wr &&
                    dut.system_cpu_dBus_cmd_payload_address == 32'hf0030008;
  initial trace_fd = $fopen("pipeline.csv", "w");
  always @(posedge clk) if (!rst) begin
    trace_cycle <= trace_cycle + 1;
    if (trace_active)
      $fwrite(trace_fd, "%0d,%0d,%0d,%08h,%08h,%0d,%0d,%08h,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
        trace_cycle, dut.system_cpu.memory_arbitration_isFiring,
        dut.system_cpu.memory_arbitration_isValid, dut.system_cpu.memory_INSTRUCTION,
        dut.system_cpu.memory_PC, dut.system_cpu.execute_arbitration_isValid,
        dut.system_cpu.execute_arbitration_isFiring, dut.system_cpu.execute_INSTRUCTION,
        dut.system_cpu.execute_arbitration_haltByOther,
        dut.system_cpu.HarvardSelectiveBypass_src0Hazard,
        dut.system_cpu.HarvardSelectiveBypass_src1Hazard,
        dut.system_cpu.memory_arbitration_isStuck,
        dut.system_cpu.decode_arbitration_isValid,
        dut.system_cpu.decode_arbitration_isFiring,
        dut.system_cpu.execute_arbitration_haltItself);
    if (timer_read) begin
      timer_reads <= timer_reads + 1;
      if (timer_reads == 0) trace_active <= 1;
      if (timer_reads == 1) trace_active <= 0;
    end
  end
endmodule
