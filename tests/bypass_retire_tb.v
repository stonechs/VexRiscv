
module check;
`ifdef AREA_DSP_REG
  GSR GSR(.GSRI(1'b1));
`endif
reg clk=0,rst=1,iv=0;
reg [31:0] r=32'h592af901,inst=0,data=0;
reg [31:0] rom[0:2047],ram[0:1023];
reg [2:0] pending=0;
wire resp=pending==1;
wire iready=r[2] | r[6];
wire dready=(r[1] | r[4]) && pending==0;
integer h1=0,h2=0,db=0,priorityhit=0,clocks=0,commits=0,exhold=0,waits=0,busy=0,loads=0,i,byte_idx;
always #5 clk=~clk;
initial begin
    $readmemh("rom.hex",rom);
    repeat(6) @(negedge clk);
    #1 rst=0;
end

    VexRiscv
`ifndef NATIVE_AREA
    #(.HELD_IRAM(1), .FETCH_PC_WIDTH(13))
`endif
    g(.io_mainClk(clk),.resetCtrl_mainClkReset(rst),.resetCtrl_systemReset(rst),
`ifdef AREA_TRAP
       .timerInterrupt(1'b1),
`else
       .timerInterrupt(1'b0),
`endif
       .externalInterrupt(1'b0),.softwareInterrupt(1'b0),
       .debug_bus_cmd_valid(1'b0),.debug_bus_cmd_payload_wr(1'b0),
       .debug_bus_cmd_payload_address(8'd0),.debug_bus_cmd_payload_data(32'd0),
       .iBus_cmd_ready(iready),.iBus_rsp_valid(iv),.iBus_rsp_payload_inst(inst),
       .iBus_rsp_payload_error(1'b0),.dBus_cmd_ready(dready),
       .dBus_rsp_ready(resp),.dBus_rsp_data(data),.dBus_rsp_error(1'b0));

`ifdef RF_ZERO_BOOT
// This configuration has no reset-time write to x0. Check the initialized
// word from the first clock, even while reset holds the pipeline idle.
always @(posedge clk) begin
    if (g.RegFilePlugin_regFile[0] !== 32'b0)
        $fatal(1,"x0 is not zero at cycle %0d",clocks);
    if (g.lastStageRegFileWrite_valid && g.lastStageRegFileWrite_payload_address == 0)
        $fatal(1,"unexpected write to x0 at cycle %0d",clocks);
end
`endif

`ifdef RF_FALL_WRITE
// Track the previous MEM writer in the monitor only. Its result must be
// visible on each matching synchronous RF port at the next EX cycle.
reg [1:0] prior_match = 0;
reg [31:0] prior_data;
reg write_enable = 0;
reg [4:0] write_rd;
reg [31:0] write_data;
always @(negedge clk) if (!rst) begin
    write_enable <= g.lastStageRegFileWrite_valid;
    write_rd <= g.lastStageRegFileWrite_payload_address;
    write_data <= g.lastStageRegFileWrite_payload_data;
end
always @(posedge clk) if (!rst) begin
    if (write_enable !== g.lastStageRegFileWrite_valid ||
        (write_enable && (write_rd !== g.lastStageRegFileWrite_payload_address ||
                          write_data !== g.lastStageRegFileWrite_payload_data ||
                          g.RegFilePlugin_regFile[write_rd] !== write_data)))
        $fatal(1,"RF falling write or retirement mismatch at %0d",clocks);
    prior_match[0] <= write_enable && write_rd == g.AreaRegFile_src[19:15];
    prior_match[1] <= write_enable && write_rd == g.AreaRegFile_src[24:20];
    prior_data <= write_data;
    if (prior_match[0] && g.RegFilePlugin_regFile_spinal_port0 !== prior_data)
        $fatal(1,"rs1 stale after falling write at %0d",clocks);
    if (prior_match[1] && g.RegFilePlugin_regFile_spinal_port1 !== prior_data)
        $fatal(1,"rs2 stale after falling write at %0d",clocks);
end
`else
wire [1:0] prior_match = g.wb_hit;
`endif

always @(posedge clk) if (!rst) begin
    clocks<=clocks+1;
    if (g.execute_arbitration_isValid) begin
      if (prior_match[0]) h1<=h1+1;
      if (prior_match[1]) h2<=h2+1;
      if (&prior_match) db<=db+1;
`ifdef NATIVE_AREA
      if ((prior_match[0] && g.memHit0) || (prior_match[1] && g.memHit1)) priorityhit<=priorityhit+1;
`else
      if ((prior_match[0] && g.when_HarvardSelectiveBypass_l208) || (prior_match[1] && g.when_HarvardSelectiveBypass_l209)) priorityhit<=priorityhit+1;
`endif
    end
    r<={r[30:0],r[31]^r[21]^r[1]^r[0]};
`ifdef NATIVE_AREA
    // The one-entry synchronous RAM response must match its accepted PC,
    // including cycles when no command issues because Decode is blocked.
    if (g.AreaFetch_iBusRsp_output_valid && inst !== rom[g.decode_PC[12:2]])
        $fatal(1,"held fetch mismatch %d",clocks);
`else
    if (g.IBusSimplePlugin_pending_value>1 || g.IBusSimplePlugin_rspJoin_rspBuffer_discardCounter!=0 ||
         g.IBusSimplePlugin_pending_value!={1'b0,g.IBusSimplePlugin_iBusRsp_stages_1_input_valid} ||
         (g.IBusSimplePlugin_rspJoin_rspBuffer_c_io_occupancy && iv)) $fatal(1,"fetch invariant %d",clocks);
`endif
    if (clocks>20000) $fatal(1,"timeout");
    iv<=g.iBus_cmd_valid && iready;
    if (g.iBus_cmd_valid && iready) inst<=rom[g.iBus_cmd_payload_pc[12:2]];
    if (g.execute_arbitration_isStuck) exhold<=exhold+1;
    if (g.dBus_cmd_valid && !dready) busy<=busy+1;
    if (pending>1) waits<=waits+1;
    if (g.memory_arbitration_isFiring) begin
       commits<=commits+1;
`ifdef COMPARE_CYCLES
       $display("CYCLE %0d",clocks);
`endif
       $display("RET %h %h %b %h %h",g.memory_PC,g.memory_INSTRUCTION,
                g.lastStageRegFileWrite_valid,
                g.lastStageRegFileWrite_valid ? g.lastStageRegFileWrite_payload_address : 5'd0,
                g.lastStageRegFileWrite_valid ? g.lastStageRegFileWrite_payload_data : 32'd0);
    end
    if (pending!=0) pending<=pending-1'b1;
    if (g.dBus_cmd_valid) begin
       if (dready && !g.dBus_cmd_payload_wr) begin
          pending<=1+r[9:8]; loads<=loads+1;
          data<=ram[g.dBus_cmd_payload_address[11:2]];
       end
       if (dready && g.dBus_cmd_payload_wr) begin
`ifdef COMPARE_CYCLES
          $display("CYCLE %0d",clocks);
`endif
          $display("STORE %h %h %h",g.dBus_cmd_payload_address,g.dBus_cmd_payload_mask,g.dBus_cmd_payload_data);
          for (byte_idx=0; byte_idx<4; byte_idx=byte_idx+1)
            if (g.dBus_cmd_payload_mask[byte_idx])
              ram[g.dBus_cmd_payload_address[11:2]][8*byte_idx +: 8] <=
                g.dBus_cmd_payload_data[8*byte_idx +: 8];
          if (g.dBus_cmd_payload_address==32'h2000) begin
              if (g.dBus_cmd_payload_data!==32'h80000001 || commits<100) $fatal(1,"failed status or coverage");
              $display("PASS clocks=%0d commits=%0d EXheld=%0d reads=%0d responseWait=%0d commandWait=%0d",clocks,commits+g.memory_arbitration_isFiring,exhold,loads,waits,busy);
              $display("WB hits rs1=%0d rs2=%0d both=%0d memPriority=%0d",h1,h2,db,priorityhit); $finish;
          end
       end
    end
end
endmodule
