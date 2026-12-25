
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
    if ((dut.system_apbBridge_io_apb_PSEL[0] && dut.system_apbBridge_io_apb_PENABLE && !dut.system_apbBridge_io_apb_PWRITE && dut.system_timerSel) && dut.system_timer_io_apb_PADDR == 5'h18) begin
      if (active) $display("PROFILE ticks=%0d retired=%0d raw=%0d dspRaw=%0d",ticks,retired,raw,dspRaw);
      active <= !active;
    end
  end
