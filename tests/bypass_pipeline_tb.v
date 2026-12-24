
module check;
reg clk=0,rst=1,iv=0;
reg [31:0] r=32'h592af901,inst=0,data=0;
reg [31:0] rom[0:2047],ram[0:1023];
reg [2:0] pending=0;
wire resp=pending==1;
wire iready=r[2] | r[6];
wire dready=(r[1] | r[4]) && pending==0;
integer h1=0,h2=0,db=0,priorityhit=0,clocks=0,commits=0,exhold=0,waits=0,busy=0,loads=0,i;
always #5 clk=~clk;
initial begin
    $readmemh("rom.hex",rom);
    repeat(6) @(negedge clk);
    #1 rst=0;
end

    VexRiscv #(.HELD_IRAM(1), .FETCH_PC_WIDTH(13)) g(.io_mainClk(clk),.resetCtrl_mainClkReset(rst),.resetCtrl_systemReset(rst),
       .timerInterrupt(1'b0),.externalInterrupt(1'b0),.softwareInterrupt(1'b0),
       .debug_bus_cmd_valid(1'b0),.debug_bus_cmd_payload_wr(1'b0),
       .debug_bus_cmd_payload_address(8'd0),.debug_bus_cmd_payload_data(32'd0),
       .iBus_cmd_ready(iready),.iBus_rsp_valid(iv),.iBus_rsp_payload_inst(inst),
       .iBus_rsp_payload_error(1'b0),.dBus_cmd_ready(dready),
       .dBus_rsp_ready(resp),.dBus_rsp_data(data),.dBus_rsp_error(1'b0));

    Candidate #(.FETCH_PC_WIDTH(13)) c(.io_mainClk(clk),.resetCtrl_mainClkReset(rst),.resetCtrl_systemReset(rst),
       .timerInterrupt(1'b0),.externalInterrupt(1'b0),.softwareInterrupt(1'b0),
       .debug_bus_cmd_valid(1'b0),.debug_bus_cmd_payload_wr(1'b0),
       .debug_bus_cmd_payload_address(8'd0),.debug_bus_cmd_payload_data(32'd0),
       .iBus_cmd_ready(iready),.iBus_rsp_valid(iv),.iBus_rsp_payload_inst(inst),
       .iBus_rsp_payload_error(1'b0),.dBus_cmd_ready(dready),
       .dBus_rsp_ready(resp),.dBus_rsp_data(data),.dBus_rsp_error(1'b0));

always @(posedge clk) if (!rst) begin
    clocks<=clocks+1;
    if (g.execute_arbitration_isValid) begin
      if (g.wb_hit[0]) h1<=h1+1;
      if (g.wb_hit[1]) h2<=h2+1;
      if (&g.wb_hit) db<=db+1;
      if ((g.wb_hit[0] && g.when_HarvardSelectiveBypass_l208) || (g.wb_hit[1] && g.when_HarvardSelectiveBypass_l209)) priorityhit<=priorityhit+1;
      if (g.execute_RS1_USE && g.execute_RS1!==c.execute_RS1) $fatal(1,"RS1 %d",clocks);
      if (g.execute_RS2_USE && g.execute_RS2!==c.execute_RS2) $fatal(1,"RS2 %d",clocks);
    end
    r<={r[30:0],r[31]^r[21]^r[1]^r[0]};
    if (g.decode_arbitration_isValid!==c.decode_arbitration_isValid ||
        (g.decode_arbitration_isValid && {g.decode_PC,g.decode_INSTRUCTION}!=={c.decode_PC,c.decode_INSTRUCTION})) $fatal(1,"decode %d",clocks);
    if (g.IBusSimplePlugin_pending_value>1 || g.IBusSimplePlugin_rspJoin_rspBuffer_discardCounter!=0 ||
         g.IBusSimplePlugin_pending_value!={1'b0,g.IBusSimplePlugin_iBusRsp_stages_1_input_valid} ||
         (g.IBusSimplePlugin_rspJoin_rspBuffer_c_io_occupancy && iv)) $fatal(1,"fetch invariant %d",clocks);
    if (clocks>20000) $fatal(1,"timeout");
    if (g.iBus_cmd_valid!==c.iBus_cmd_valid || (g.iBus_cmd_valid && g.iBus_cmd_payload_pc!==c.iBus_cmd_payload_pc)) $fatal(1,"fetch %d",clocks);
    iv<=g.iBus_cmd_valid && iready;
    if (g.iBus_cmd_valid && iready) inst<=rom[g.iBus_cmd_payload_pc[12:2]];
    if (g.execute_arbitration_isStuck) exhold<=exhold+1;
    if (g.dBus_cmd_valid && !dready) busy<=busy+1;
    if (pending>1) waits<=waits+1;
    if (g.memory_arbitration_isFiring!==c.memory_arbitration_isFiring) $fatal(1,"retire valid %d",clocks);
    if (g.memory_arbitration_isFiring) begin
       commits<=commits+1;
       if ({g.memory_PC,g.memory_INSTRUCTION}!=={c.memory_PC,c.memory_INSTRUCTION}) $fatal(1,"retire %d",clocks);
    end
    if (g.lastStageRegFileWrite_valid!==c.lastStageRegFileWrite_valid ||
        (g.lastStageRegFileWrite_valid && {g.lastStageRegFileWrite_payload_address,g.lastStageRegFileWrite_payload_data}!=={c.lastStageRegFileWrite_payload_address,c.lastStageRegFileWrite_payload_data})) $fatal(1,"wb %d",clocks);
    if (g.dBus_cmd_valid!==c.dBus_cmd_valid) $fatal(1,"data valid %d",clocks);
    if (pending!=0) pending<=pending-1'b1;
    if (g.dBus_cmd_valid) begin
       if ({g.dBus_cmd_payload_address,g.dBus_cmd_payload_wr,g.dBus_cmd_payload_mask}!=={c.dBus_cmd_payload_address,c.dBus_cmd_payload_wr,c.dBus_cmd_payload_mask}) $fatal(1,"dbus %d",clocks);
       if (g.dBus_cmd_payload_wr && g.dBus_cmd_payload_data!==c.dBus_cmd_payload_data) $fatal(1,"store %d",clocks);
       if (dready && !g.dBus_cmd_payload_wr) begin
          pending<=1+r[9:8]; loads<=loads+1;
          data<=ram[g.dBus_cmd_payload_address[11:2]];
       end
       if (dready && g.dBus_cmd_payload_wr) begin
          ram[g.dBus_cmd_payload_address[11:2]]<=g.dBus_cmd_payload_data;
          if (g.dBus_cmd_payload_address==32'h2000) begin
              if (g.dBus_cmd_payload_data!==32'h80000001 || commits<100) $fatal(1,"failed status or coverage");
              $display("PASS clocks=%0d commits=%0d EXheld=%0d reads=%0d responseWait=%0d commandWait=%0d",clocks,commits,exhold,loads,waits,busy);
              $display("WB hits rs1=%0d rs2=%0d both=%0d memPriority=%0d",h1,h2,db,priorityhit); $finish;
          end
       end
    end
end
endmodule
