`timescale 1ns/1ps
// Exercise the real CPU decoder, DSP and MEM formatter together. Inject
// operands at EX and a word at the bus response, leaving lane logic intact.
module dsp_lane_tb;
  GSR GSR(1'b1);
  reg clk = 0, stall = 0;
  reg [31:0] insn, base, word, shifted, expected, address;
  integer i, lane, width, n = 0, seed = 507;
  VexRiscv dut(.io_mainClk(clk), .resetCtrl_systemReset(1'b0),
               .resetCtrl_mainClkReset(1'b0), .dBus_rsp_data(word));

  task check;
    begin
`ifdef FAZY_EARLY_DECODE
      // Clock Decode into EX without disturbing the previous MEM result.
      force dut.memory_arbitration_isStuck = 1'b1;
      #2; clk = 1; #2; clk = 0;
      force dut.memory_arbitration_isStuck = stall;
`endif
      #2; clk = 1; #2;
      if (dut.memory_MEMORY_ADDRESS_LOW !== address[1:0] ||
          dut.AreaHazard_forward !== expected)
        $fatal(1, "addr=%h data=%h stall=%b got=%h want=%h",
               address, word, stall, dut.AreaHazard_forward, expected);
      n = n + 1;
      clk = 0; #2;
    end
  endtask

  initial begin
`ifdef FAZY_EARLY_DECODE
    force dut.decode_INSTRUCTION = insn;
    force dut.execute_arbitration_isStuck = 1'b0;
`else
    force dut.execute_INSTRUCTION = insn;
`endif
    force dut.execute_RS1 = base;
    force dut.execute_RS2 = 32'hdeadbeef;
    force dut.execute_arbitration_isValid = 1'b1;
    force dut.memory_arbitration_isStuck = stall;
    for (i = 0; i < 128; i = i + 1) begin
      word = $random(seed);
      for (lane = 0; lane < 4; lane = lane + 1) begin
        address = ($random(seed) & 32'hfffffffc) | lane;
        shifted = word >> (8 * lane);
        for (width = 0; width <= 5; width = width + 1) begin
          if (width == 3 || (width[0] && lane[0]) || (width == 2 && lane != 0))
            continue;
          case (width)
            0: expected = {{24{shifted[7]}}, shifted[7:0]};
            1: expected = {{16{shifted[15]}}, shifted[15:0]};
            2: expected = word;
            4: expected = {24'd0, shifted[7:0]};
            5: expected = {16'd0, shifted[15:0]};
          endcase
          insn = {$random(seed)} & 32'hfff00000;
          insn = insn | (width << 12) | 32'h00008183;
          base = address - {{20{insn[31]}}, insn[31:20]};
          stall = 0;
          check();
          // A following MULH requests the high word during a held load.
          stall = 1;
          insn = 32'h022091b3;
          base = ~base;
          check();
        end
      end
    end
    $display("PASS DSP address lane and stall checks=%0d", n);
    $finish;
  end
endmodule
