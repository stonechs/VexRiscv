`timescale 1ns/1ps
// Inject only at Decode. Exercise the real EX/MEM valid bits, DSP/FF
// result, falling-edge RF write, synchronous re-read and D-bus handshake.
module raw_interlock_tb;
  GSR GSR(1'b1);
  reg clk = 0, reset = 1, response = 0, next_response = 0;
  // The board registers load responses on the rising edge.
  always @(posedge clk) response <= next_response;
  localparam [31:0] NOP = 32'h00000013;
  reg [31:0] insn = NOP;
  integer stalls = 0, stores = 0, loads = 0;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(reset),
    .resetCtrl_mainClkReset(reset), .debug_bus_cmd_valid(1'b0),
    .dBus_cmd_ready(1'b1), .dBus_rsp_ready(response),
    .dBus_rsp_error(1'b0), .dBus_rsp_data(32'h81ab3456));

  always @(posedge clk) if (!reset && dut.dBus_cmd_valid) begin
    if (dut.dBus_cmd_payload_wr) begin
      stores = stores + 1;
      if (dut.dBus_cmd_payload_data !== 32'h81ab3456)
        $fatal(1, "store used stale data");
    end else loads = loads + 1;
  end

  task step(input [31:0] op, input blocked);
    begin
      insn = op;
      #3; clk = 1; #3;
      if (dut.rawStall !== blocked || dut.execute_arbitration_isStuck !== blocked)
        $fatal(1, "bad stall EX=%h MEM=%h expected=%b raw=%b stuck=%b",
               dut.execute_INSTRUCTION, dut.memory_INSTRUCTION, blocked,
               dut.rawStall, dut.execute_arbitration_isStuck);
      if (blocked) begin
        stalls = stalls + 1;
        if (dut.dBus_cmd_valid !== 0 || dut.AreaBranch_jumpInterface_valid !== 0 ||
            dut.decode_arbitration_isStuck !== 1)
          $fatal(1, "side effect or decode advance during RAW stall");
      end
      clk = 0; #3;
    end
  endtask

  initial begin
    force dut.decode_INSTRUCTION = insn;
    force dut.decode_arbitration_isValid = 1'b1;
    #3; clk = 1; #3; clk = 0; #3; reset = 0;
    step(32'h00700093, 0); // addi x1,x0,7
    step(32'h00108133, 1); // add x2,x1,x1, both ports collide
    if (dut.execute_RS1 !== 0 || dut.execute_RS2 !== 0 ||
        dut.RegFilePlugin_regFile[1] !== 7) $fatal(1, "bad RF edge or bypass still active");
    step(32'h00110193, 0); // held in Decode
    if (dut.execute_RS1 !== 7 || dut.execute_RS2 !== 7 ||
        dut.memory_arbitration_isValid !== 0) $fatal(1, "RF reread or bubble failed");
    step(32'h00110193, 1); // addi x3,x2,1, rs1 only
    step(NOP, 0);
    step(NOP, 0);
    if (dut.RegFilePlugin_regFile[3] !== 15) $fatal(1, "bad ALU chain");
    step(32'h00400213, 0); // addi x4,x0,4
    step(32'h00400293, 0); // immediate aliases x4
    step(32'h00500333, 1); // add x6,x0,x5, rs2 only
    step(NOP, 0);
    step(NOP, 0);
    if (dut.RegFilePlugin_regFile[6] !== 4) $fatal(1, "rs2 reread failed");
    step(32'h00100013, 0); // discarded x0 write
    step(32'h00002383, 0); // lw x7,0(x0)
    step(32'h00702023, 1); // sw x7,0(x0), response delayed
    step(NOP, 1);
    if (dut.RegFilePlugin_regFile[7] !== 0) $fatal(1, "premature load write");
    next_response = 1;
    step(NOP, 1);          // response writes on this falling edge
    next_response = 0;
    step(NOP, 0);
    step(NOP, 0);
    if (loads != 1 || stores != 1) $fatal(1, "wrong transaction count");
    step(32'h00800413, 0); // addi x8,x0,8
    step(32'h00040063, 1); // beq x8,x0,0, stale operand would take the branch
    step(NOP, 0);
    if (dut.AreaBranch_jumpInterface_valid !== 0) $fatal(1, "stale branch operand");
    step(32'h01000493, 0); // addi x9,x0,16
    force dut.execute_PC = 32'h00001ffc;
    step(32'h000484e7, 1); // jalr x9,0(x9), read the old base and replace it with PC+4
    step(NOP, 0);
    if (dut.AreaBranch_jumpInterface_valid !== 1 || dut.AreaFetch_targetBase !== 16)
      $fatal(1, "JALR did not resume with the updated target");
    step(NOP, 0);
    if (dut.RegFilePlugin_regFile[9] !== 32'h00002000) $fatal(1, "bad JALR link");
    $display("PASS RAW interlock stalls=%0d loads=%0d stores=%0d", stalls, loads, stores);
    $finish;
  end
endmodule
