  // Independent binary counter checks the reset delay, including re-entry
  // during loader HOLD. Both implementations share the input synchronizer.
  reg [5:0] reset_count = 0;
  always @(posedge clk) begin
    if (dut.resetCtrl_mainClkResetUnbuffered !== (reset_count != 63))
      $fatal(1,"Reset delay changed at step %0d", reset_count);
    if (dut.io_asyncReset_buffercc_io_dataOut) reset_count <= 0;
    else if (reset_count != 63) reset_count <= reset_count + 1'b1;
  end

  // A return waiting behind a stalled APB instruction must not
  // redirect that instruction. Check both the held and resumed cycles.
  reg held_ex = 0, held_prediction = 0;
  always @(posedge clk) begin
    if (!rst && !hold && !dut.resetCtrl_systemReset) begin
      if (held_ex && held_prediction !== dut.system_cpu.execute_AreaBranch_rasPred)
        $fatal(1,"RAS prediction moved during EX stall");
      if (dut.system_cpu.execute_arbitration_isValid &&
          dut.system_cpu.execute_AreaBranch_rasPred && !dut.system_cpu.execute_AreaBranch_exRet)
        $fatal(1,"RAS prediction attached to a non-return");
      held_ex <= dut.system_cpu.execute_arbitration_isStuck;
      held_prediction <= dut.system_cpu.execute_AreaBranch_rasPred;
    end else held_ex <= 0;
  end

  // A read response uses the previous APB selection and the live counter.
  // Check the word on both CPU clock edges, including a change of device.
  reg check_apb=0, check_cycles=0, check_timer=0;
  reg [31:0] check_gpio=0;
  integer apb_checks=0;
  reg reported=0;
  always @(posedge clk) begin
    check_apb <= !rst && !hold && dut.system_apbBridge_io_apb_PSEL[0] &&
                 dut.system_apbBridge_io_apb_PENABLE && !dut.system_apbBridge_io_apb_PWRITE;
    check_cycles <= dut.system_timerSel && dut.system_regIndex == 6;
    check_timer <= dut.system_timerSel && dut.system_regIndex == 5;
    check_gpio <= dut.system_gpioSel ? dut.system_gpioACtrl_io_apb_PRDATA : 0;
    if (!rst && !hold && check_apb) begin
      apb_checks <= apb_checks + 1;
      if (!dut.system_apbCmdBus_rsp_valid || dut.system_dataMaster_rsp_payload_data !==
          (check_cycles ? dut.system_timer_io_cycleCount :
           check_timer ? {16'd0,dut.system_timer_io_cycleCount[31:16]} : check_gpio))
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
         check_timer ? {16'd0,dut.system_timer_io_cycleCount[31:16]} : check_gpio))
      $fatal(1,"APB read mismatch at RF write edge");
  end
