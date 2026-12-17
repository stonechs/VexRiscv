`timescale 1ns/1ps
module address_gen_tb;
  reg [31:0] base, instruction, expected;
  reg [11:0] imm;
  integer i, j, kind;
  MuraxJtag dut (.io_mainClk(1'b0), .io_asyncReset(1'b1), .io_loaderHold(1'b0),
    .io_loaderCyc(1'b0), .io_loaderWe(1'b0), .io_loaderAdr(32'd0),
    .io_loaderDat(32'd0), .io_loaderSel(4'd0), .io_jtag_tms(1'b0),
    .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_gpioA_read(32'd0));
  initial begin
    for (j = 0; j < 4; j = j + 1)
      for (kind = 0; kind < 2; kind = kind + 1)
        for (i = 0; i < 4096; i = i + 1) begin
          case (j)
            0: base = 32'h00000000;
            1: base = 32'hffffffff;
            2: base = 32'h80001fff;
            3: base = 32'h7ffff800;
          endcase
          imm = i[11:0];
          if (kind == 0) instruction = {imm, 5'd3, 3'd2, 5'd4, 7'h03};
          else instruction = {imm[11:5], 5'd4, 5'd3, 3'd2, imm[4:0], 7'h23};
          expected = base + {{20{imm[11]}}, imm};
          force dut.system_cpu.execute_RS1 = base;
          force dut.system_cpu.execute_INSTRUCTION = instruction;
          #1;
          if (dut.system_cpu.execute_SRC_ADD !== expected)
            $fatal(1, "address mismatch base=%h insn=%h got=%h expected=%h", base,
              instruction, dut.system_cpu.execute_SRC_ADD, expected);
        end
    $display("PASS address generation: 32768 vectors");
    $finish;
  end
endmodule
