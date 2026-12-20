`timescale 1ns/1ps
module bus_loader_guard_tb;
  reg hold = 0, valid = 0, apb_ready = 0, pending = 0, rsp = 0;
  reg ram_hit = 0, apb_hit = 0;
  reg expected_ready, expected_ram, expected_apb;
  integer h, v, r, p, s, t, count = 0;
  MuraxJtag dut(.io_mainClk(1'b0), .io_asyncReset(1'b1),
    .io_loaderHold(hold), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(32'd0));
  initial begin
    force dut.system_mainBusDecoder_logic_hits_0 = ram_hit;
    force dut.system_mainBusDecoder_logic_hits_1 = apb_hit;
    force dut.system_dataMaster_cmd_valid = valid;
    force dut.system_apbBridge_io_pipelinedMemoryBus_cmd_ready = apb_ready;
    force dut.system_mainBusDecoder_logic_pending = pending;
    force dut.system_dataMaster_rsp_valid = rsp;
    for (h=0; h<3; h=h+1) for (v=0; v<2; v=v+1)
    for (r=0; r<2; r=r+1) for (p=0; p<2; p=p+1)
    for (s=0; s<2; s=s+1) for (t=0; t<2; t=t+1) begin
      ram_hit = h == 1; apb_hit = h == 2; valid = v; apb_ready = r;
      pending = p; rsp = s; hold = t;
      #1;
      expected_ready = !hold && (!apb_hit || apb_ready) && !(pending && !rsp);
      expected_ram = valid && ram_hit && !hold && !(pending && !rsp);
      expected_apb = valid && apb_hit && !hold && !(pending && !rsp);
      if (dut.system_dataMaster_cmd_ready !== expected_ready ||
          dut.system_cpuRamBus_cmd_valid !== expected_ram ||
          dut.system_apbBridge_io_pipelinedMemoryBus_cmd_valid !== expected_apb)
        $fatal(1, "loader guard mismatch hit=%d hold=%b pending=%b rsp=%b", h, hold, pending, rsp);
      count = count + 1;
    end
    $display("PASS bus loader guard %0d cases", count);
    $finish;
  end
endmodule
