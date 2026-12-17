`timescale 1ns/1ps
module bubble_profile_tb;
  reg clk = 0, rst = 1;
  always #10 clk = ~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0)
  );
  wire timer_read = dut.system_mailbox.io_apb_PSEL[0] &&
    dut.system_mailbox.io_apb_PENABLE && !dut.system_mailbox.io_apb_PWRITE &&
    dut.system_mailbox.io_apb_PADDR == 12'h008;
  wire retired = dut.system_cpu.memory_arbitration_isFiring;
  wire mem_wait = dut.system_cpu.memory_arbitration_isValid && !retired;
  wire dep = dut.system_cpu.execute_arbitration_isValid &&
    (dut.system_cpu.HarvardSelectiveBypass_src0Hazard ||
     dut.system_cpu.HarvardSelectiveBypass_src1Hazard);
  wire redirect = dut.system_cpu.IBusSimplePlugin_externalFlush;
  wire no_decode = !dut.system_cpu.decode_arbitration_isValid;
  wire no_execute = !dut.system_cpu.execute_arbitration_isValid;
  wire fetch_wait = !dut.system_cpu.iBus_rsp_valid;
  reg timer_read_q = 0;
  integer active = 0, cycles = 0, retired_count = 0, fd;
  initial begin
    fd = $fopen("bubbles.csv", "w");
    if (!fd) $fatal(1, "Cannot open trace");
    $fdisplay(fd, "cycle,retired,mem_pc,mem_insn,execute_pc,execute_insn,mask,mem_valid,exec_valid,exec_fire,exec_stuck,exec_remove,exec_self,exec_other,src0,src1,correction,dbus_cmd,dbus_rsp");
    #1;
    $readmemh("lane0.hex", dut.system_ram.ram_symbol0);
    $readmemh("lane1.hex", dut.system_ram.ram_symbol1);
    $readmemh("lane2.hex", dut.system_ram.ram_symbol2);
    $readmemh("lane3.hex", dut.system_ram.ram_symbol3);
    $readmemh("lane0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("lane1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("lane2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("lane3.hex", dut.system_instructionRam.ram_symbol3);
    repeat (5) @(negedge clk);
    rst = 0;
  end
  always @(posedge clk) if (!rst) begin
    timer_read_q <= timer_read;
    if (timer_read && !timer_read_q) begin
      if (!active) active = 1;
      else begin
        $fclose(fd);
        $display("PROFILE cycles=%0d retired=%0d holes=%0d", cycles, retired_count, cycles-retired_count);
        $finish;
      end
    end
    if (active) begin
      $fdisplay(fd,"%0d,%b,%08h,%08h,%08h,%08h,%02h,%b,%b,%b,%b,%b,%b,%b,%b,%b,%b,%b,%b", cycles, retired,
        dut.system_cpu.memory_PC, dut.system_cpu.memory_INSTRUCTION,
        dut.system_cpu.execute_PC, dut.system_cpu.execute_INSTRUCTION,
        {2'b0, fetch_wait, no_execute, no_decode, redirect, dep, mem_wait},
        dut.system_cpu.memory_arbitration_isValid,
        dut.system_cpu.execute_arbitration_isValid,
        dut.system_cpu.execute_arbitration_isFiring,
        dut.system_cpu.execute_arbitration_isStuck,
        dut.system_cpu.execute_arbitration_removeIt,
        dut.system_cpu.execute_arbitration_haltItself,
        dut.system_cpu.execute_arbitration_haltByOther,
        dut.system_cpu.HarvardSelectiveBypass_src0Hazard,
        dut.system_cpu.HarvardSelectiveBypass_src1Hazard,
        dut.system_cpu.IBusSimplePlugin_fetchPc_correction,
        dut.system_cpu.dBus_cmd_valid, dut.system_cpu.dBus_rsp_ready);
      cycles = cycles + 1;
      if (retired) retired_count = retired_count + 1;
    end
    if ($time > 100000000) $fatal(1, "Profile timeout");
  end
endmodule
