`timescale 1ns/1ps
module coremark_v25_tb;
  reg clk=0, rst=1, hold=1, cyc=0;
  reg [31:0] adr=0, dat=0;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  wire [39:0] mailbox;
  integer i;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(1'b1),
    .io_loaderAdr(adr), .io_loaderDat(dat), .io_loaderSel(4'hf),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0), .io_debugMailbox(mailbox));
  initial begin
    // Let the generated RAM's own initialization complete before replacing it.
    #1;
    $readmemh("i0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("i1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("i2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("i3.hex", dut.system_instructionRam.ram_symbol3);
    $readmemh("d0.hex", d0); $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2); $readmemh("d3.hex", d3);
    for(i=0; i<1024; i=i+1) begin
      @(negedge clk); cyc=1; adr=32'h2000+4*i; dat={d3[i],d2[i],d1[i],d0[i]};
    end
    @(negedge clk); cyc=0; hold=0;
    repeat(5) @(negedge clk); rst=0;
    wait(mailbox[39:32] != 0);
    if(mailbox[31:30] !== 2'b10 || mailbox[29:0] == 0)
      $fatal(1, "CoreMark CRC failed: %h", mailbox);
    $display("PASS CoreMark CRC cycles=%0d", mailbox[29:0]);
    $finish;
  end
  initial begin #2000000000; $fatal(1, "CoreMark timeout"); end
  // Opt in with +WAVEFORM. Keep normal regressions free of trace I/O.
  initial if ($test$plusargs("WAVEFORM")) begin
    $dumpfile("coremark.vcd");
    $dumpvars(1, coremark_v25_tb);
    $dumpvars(1, dut.system_cpu);
  end
  integer timer_reads=0, retired=0, elapsed=0;
  reg measuring=0;
  wire timer_read = dut.system_cpu_dBus_cmd_valid && dut.system_dataMaster_cmd_ready &&
    !dut.system_cpu_dBus_cmd_payload_wr && dut.system_cpu_dBus_cmd_payload_address == 32'hf0030008;
  always @(posedge clk) if (!rst) begin
    if (timer_read) begin
      timer_reads <= timer_reads + 1;
      if (timer_reads == 0) measuring <= 1;
      else if (timer_reads == 1) begin
        measuring <= 0;
        $display("IPC_WINDOW retired=%0d cycles=%0d", retired, elapsed);
      end
    end
    if (measuring) begin
      elapsed <= elapsed + 1;
      if (dut.system_cpu.memory_arbitration_isFiring) retired <= retired + 1;
    end
  end
endmodule
