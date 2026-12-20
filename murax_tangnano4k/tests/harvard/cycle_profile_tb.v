`timescale 1ns/1ps
module profile_tb;
  reg clk = 0, rst = 1;
  always #10 clk = ~clk;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(1'b0), .io_loaderCyc(1'b0), .io_loaderWe(1'b0),
    .io_loaderAdr(32'd0), .io_loaderDat(32'd0), .io_loaderSel(4'd0),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0)
  );
  integer counts[0:10];
  integer attributed_cycles[0:10];
  integer last_retire = 0;
  integer opcode_counts[0:1023];
  integer i, total = 0, cycles = 0, active = 0;
  reg timer_read_q = 0;
  wire timer_read = dut.system_mailbox.io_apb_PSEL[0] &&
    dut.system_mailbox.io_apb_PENABLE && !dut.system_mailbox.io_apb_PWRITE &&
    dut.system_mailbox.io_apb_PADDR == 12'h008;
  wire [31:0] insn = dut.system_cpu.execute_INSTRUCTION;
  function integer category(input [31:0] x);
    begin
      case (x[6:0])
        7'h03: category = 0; // load
        7'h23: category = 1; // store
        7'h63: category = 2; // conditional branch
        7'h6f, 7'h67: category = 3; // jump
        7'h13: category = (x[14:12] == 1 || x[14:12] == 5) ? 6 : 4;
        7'h33: begin
          if (x[31:25] == 1) category = x[14:12] < 4 ? 7 : 8;
          else if (x[14:12] == 1 || x[14:12] == 5) category = 6;
          else category = 5;
        end
        7'h37, 7'h17: category = 9;
        7'h73: category = 10;
        default: category = -1;
      endcase
    end
  endfunction
  integer trace_fd;
  initial trace_fd = $fopen("cycles.csv", "w");
  integer k;
  initial begin
    for (i=0; i<11; i=i+1) begin counts[i]=0; attributed_cycles[i]=0; end
    for (i=0; i<1024; i=i+1) opcode_counts[i]=0;
    #1;
    $readmemh("lane0.hex", dut.system_ram.ram_symbol0);
    $readmemh("lane1.hex", dut.system_ram.ram_symbol1);
    $readmemh("lane2.hex", dut.system_ram.ram_symbol2);
    $readmemh("lane3.hex", dut.system_ram.ram_symbol3);
`ifdef HARVARD
    $readmemh("lane0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("lane1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("lane2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("lane3.hex", dut.system_instructionRam.ram_symbol3);
`endif
    repeat (5) @(negedge clk);
    rst=0;
  end
  always @(posedge clk) begin
    if (!rst) begin
      timer_read_q <= timer_read;
      if (timer_read && !timer_read_q) begin
        if (active == 0) active = 1;
        else begin
          $display("CYCLES %0d TOTAL %0d", cycles, total);
          for (i=0; i<11; i=i+1) begin
            $display("CLASS %0d %0d", i, counts[i]);
            $display("ATTR %0d %0d", i, attributed_cycles[i]);
          end
          $display("TAIL %0d", cycles-last_retire);
          for (i=0; i<1024; i=i+1)
            if (opcode_counts[i]) $display("OP %02h %0d %0d", i/8, i%8, opcode_counts[i]);
          $finish;
        end
      end
      if (active) begin
        $fdisplay(trace_fd,"%0d,%08h,%08h,%b,%b,%b,%b,%b,%b,%b,%b,%08h,%b,%b,%b,%08h",
          cycles, dut.system_cpu.execute_PC, dut.system_cpu.execute_INSTRUCTION,
          dut.system_cpu.execute_arbitration_isValid, dut.system_cpu.execute_arbitration_isFiring,
          dut.system_cpu.execute_arbitration_isStuck, dut.system_cpu.decode_arbitration_isValid,
          dut.system_cpu.decode_arbitration_isStuck,
          dut.system_cpu.iBus_cmd_valid, dut.system_cpu.iBus_cmd_ready, dut.system_cpu.iBus_rsp_valid,
          dut.system_cpu.iBus_cmd_payload_pc, dut.system_cpu.dBus_cmd_valid,
          dut.system_cpu.dBus_cmd_ready, dut.system_cpu.dBus_rsp_ready,
          dut.system_cpu.dBus_cmd_payload_address);
        cycles = cycles + 1;
        if (dut.system_cpu.execute_arbitration_isFiring) begin
          k = category(insn);
          if (k < 0) $fatal(1, "Unknown opcode %h", insn);
          counts[k] = counts[k]+1;
          attributed_cycles[k] = attributed_cycles[k] + cycles-last_retire;
          last_retire = cycles;
          opcode_counts[{insn[6:0], insn[14:12]}] = opcode_counts[{insn[6:0], insn[14:12]}]+1;
          total = total+1;
        end
      end
      if ($time > 100000000) $fatal(1, "Profile timeout");
    end
  end
endmodule
