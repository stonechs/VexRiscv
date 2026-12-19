module tb_check;
coremark_v25_tb t();
integer count=0;
always @(negedge t.clk) if(!t.rst && t.dut.system_cpu_dBus_cmd_valid) begin
 if(t.dut.system_cpu__zz_system_mainBusDecoder_logic_hits_0 !==
  { (t.dut.system_cpu_dBus_cmd_payload_address[31:20]==12'hf00),
    (t.dut.system_cpu_dBus_cmd_payload_address[31:12]==20'h80002) })
  $fatal(1,"hit mismatch addr=%h hit=%b",t.dut.system_cpu_dBus_cmd_payload_address,t.dut.system_cpu__zz_system_mainBusDecoder_logic_hits_0);
 count=count+1;
end
always @(negedge t.clk) if (!t.rst) begin
  if (t.dut.system_dataMaster_cmd_ready !==
      ((t.dut.system_mainBusDecoder_logic_pending && !t.dut.system_dataMaster_rsp_valid) ? 1'b0 :
       ((t.dut.system_mainBusDecoder_logic_hits_0 && t.dut.system_cpuRamBus_cmd_ready) ||
        (t.dut.system_mainBusDecoder_logic_hits_1 && t.dut.system_apbBridge_io_pipelinedMemoryBus_cmd_ready) ||
        !(t.dut.system_mainBusDecoder_logic_hits_0 || t.dut.system_mainBusDecoder_logic_hits_1))))
    $fatal(1,"ready differs from original decoder");
end
final $display("Checked valid dBus cycles=%0d",count);
endmodule
