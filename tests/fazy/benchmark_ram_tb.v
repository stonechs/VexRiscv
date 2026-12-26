`timescale 1ns/1ps
module benchmark_ram_tb;
  GSR GSR(.GSRI(1'b1));
  reg clk=0, rst=1, hold=1, cyc=0, we=1, done=0;
  reg [31:0] adr=0, dat=0;
  wire [31:0] rdt;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  reg [7:0] i0[0:2047], i1[0:2047], i2[0:2047], i3[0:2047];
  reg [31:0] status, cycles, detail;
  integer i;
  always #10 clk=~clk;
  MuraxJtag dut(.io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(hold), .io_loaderCyc(cyc), .io_loaderWe(we),
    .io_loaderAdr(adr), .io_loaderDat(dat), .io_loaderSel(4'hf),
    .io_loaderRdt(rdt), .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0),
    .io_jtag_tck(1'b0), .io_gpioA_read(1'b0), .io_debugMailbox());

  // Observe the CPU's final status store to decide when to emulate host hold.
  always @(posedge clk)
    if (!rst && !hold && dut.system_ramBus_cmd_valid &&
        dut.system_ramBus_cmd_payload_write &&
        dut.system_ramBus_cmd_payload_address == 32'h2000 &&
        (|dut.system_ramBus_cmd_payload_data[31:30]))
      done <= 1;

  // Independent binary counter checks the reset delay, including re-entry
  // during loader HOLD. Both implementations share the input synchronizer.
  reg [5:0] reset_count = 0;
  always @(posedge clk) begin
    if (dut.resetCtrl_mainClkResetUnbuffered !== (reset_count != 63))
      $fatal(1,"Reset delay changed at step %0d", reset_count);
    if (dut.io_asyncReset_buffercc_io_dataOut) reset_count <= 0;
    else if (reset_count != 63) reset_count <= reset_count + 1'b1;
  end

  // A read response uses the previous APB selection and the live counter.
  // Check the word on both CPU clock edges, including a change of device.
  reg check_apb=0, check_cycles=0;
  reg [31:0] check_gpio=0;
  integer apb_checks=0;
  reg reported=0;
  always @(posedge clk) begin
    check_apb <= !rst && !hold && dut.system_apbBridge_io_apb_PSEL[0] &&
                 dut.system_apbBridge_io_apb_PENABLE && !dut.system_apbBridge_io_apb_PWRITE;
    check_cycles <= dut.system_timer_io_apb_PSEL[0] && dut.system_regIndex == 6;
    check_gpio <= dut.system_gpioACtrl_io_apb_PSEL[0] ? dut.system_gpioACtrl_io_apb_PRDATA : 0;
    if (!rst && !hold && check_apb) begin
      apb_checks <= apb_checks + 1;
      if (!dut.system_apbCmdBus_rsp_valid || dut.system_dataMaster_rsp_payload_data !==
          (check_cycles ? dut.system_timer_io_cycleCount :
           check_gpio))
        $fatal(1,"APB read mismatch at response");
    end
    if (done && !hold && !reported && apb_checks != 0) begin
      $display("APB checked reads=%0d",apb_checks);
      reported <= 1;
    end
  end
  always @(negedge clk) if (!rst && !hold && check_apb) begin
    if (!dut.system_apbCmdBus_rsp_valid || dut.system_dataMaster_rsp_payload_data !==
        (check_cycles ? dut.system_timer_io_cycleCount :
         check_gpio))
      $fatal(1,"APB read mismatch at RF write edge");
  end


  integer ticks=0, retired=0, raw=0, dspRaw=0;
  reg active=0;
  always @(posedge clk) if (!rst && !hold && !done) begin
    if (active) begin
      ticks=ticks+1;
      if (dut.system_cpu.memory_arbitration_isFiring) retired=retired+1;
      if (dut.system_cpu.rawStall) begin
        raw=raw+1;
        if ((dut.system_cpu.memory_INSTRUCTION[6:0]==7'h33 && dut.system_cpu.memory_INSTRUCTION[31:25]==1) ||
           ((dut.system_cpu.memory_INSTRUCTION[6:0]==7'h33 || dut.system_cpu.memory_INSTRUCTION[6:0]==7'h13)
             && dut.system_cpu.memory_INSTRUCTION[13:12]==1)) dspRaw=dspRaw+1;
      end
    end
    if ((dut.system_apbBridge_io_apb_PSEL[0] && dut.system_apbBridge_io_apb_PENABLE && !dut.system_apbBridge_io_apb_PWRITE && dut.system_timer_io_apb_PSEL[0]) && dut.system_timer_io_apb_PADDR == 5'h18) begin
      if (active) $display("PROFILE ticks=%0d retired=%0d raw=%0d dspRaw=%0d",ticks,retired,raw,dspRaw);
      active <= !active;
    end
  end

  task read_word(input [31:0] address, output [31:0] value);
    begin
      @(negedge clk); adr=address; cyc=1; we=0;
      repeat (3) @(negedge clk);
      value=rdt;
      cyc=0;
    end
  endtask

  initial begin
    #1;
    $readmemh("i0.hex", i0); $readmemh("i1.hex", i1);
    $readmemh("i2.hex", i2); $readmemh("i3.hex", i3);
    // Exercise the same port as USER1 on both memories.
    for (i=0; i<2048; i=i+1) begin
      @(negedge clk); cyc=1; adr=4*i; dat={i3[i],i2[i],i1[i],i0[i]};
    end
    $readmemh("d0.hex", d0); $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2); $readmemh("d3.hex", d3);
    for (i=0; i<1024; i=i+1) begin
      @(negedge clk); cyc=1; adr=32'h2000+4*i; dat={d3[i],d2[i],d1[i],d0[i]};
    end
    @(negedge clk); cyc=0; hold=0;
    repeat (5) @(negedge clk); rst=0;
    wait(done);
    repeat (5) @(negedge clk);
    hold=1; rst=1;
    read_word(32'h2000, status);
    read_word(32'h2004, cycles);
    read_word(32'h2008, detail);
    if ($test$plusargs("DIRECTED")) begin
      if (status !== 32'h80000001)
        $fatal(1, "Directed result failed: status=%h", status);
      $display("PASS benchmark cycles=1");
    end else begin
      if (status !== 32'h80000000 || cycles === 0 || detail !== 0)
        $fatal(1, "RAM result failed: status=%h cycles=%h detail=%h", status, cycles, detail);
      $display("PASS benchmark cycles=%0d", cycles);
    end
    $finish;
  end
  initial begin #2000000000; $fatal(1, "Benchmark timeout"); end
endmodule
