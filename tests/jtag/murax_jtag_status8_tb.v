// Adapted from GoWinJtagLoader sync testbench ff1b2e8.
`timescale 1ns/1ps
`default_nettype none
module jtag_user1_word_loader_sync_tb #(parameter USER2_SCAN_WIDTH = 80, parameter USER2_SYS_SYNC = 0, parameter V442_MAP = 0, parameter COMPACT_PC = 0, parameter RAM_RESULTS = 0);
`ifdef AREA_DSP_REG
  GSR GSR(.GSRI(1'b1));
`endif
   reg sys_clk = 1'b0;
   reg tck = 1'b0;
   reg rst = 1'b1;
   reg tdi = 1'b0;
   reg tap_tdi = 1'b0;
   reg capture_shift = 1'b0;
   reg update = 1'b0;
   reg user1 = 1'b1;
   reg user2 = 1'b0;
   wire tdo;
   reg tdo_pad = 1'b0;
   wire hold;
   wire [7:0] status;
   wire [31:0] wb_adr, wb_dat, wb_rdt;
   wire [31:0] cpu_pc, gpio_out;
   wire [39:0] cpu_mailbox;
   reg use_cpu_debug = 1'b0;
   wire [3:0] wb_sel;
   wire wb_we, wb_cyc, wb_ack, ram_ack;
   reg ack_stall = 1'b0;
   reg expect_drop = 1'b0;
   reg [32:0] held_token = 33'd0;
   reg [32:0] sampled;
   reg [79:0] debug_sample;
   integer bit_index;
   integer cycles;
   integer capture_delay_ns = 1;
   integer capture_late = 1;
   integer capture_before = 0;
   integer deassert_mode = 0;
   always @(posedge sys_clk) begin
      if (!rst && dut.update_sync_sys && dut.scan_phase == dut.SCAN_SHIFT)
         $fatal(1, "Update overlaps USER1 SCAN_SHIFT at t=%0t: tck_rise=%b tck_fall=%b capture_shift=%b",
                $time, dut.tck_rise_sys, dut.tck_fall_sys,
                dut.capture_shift_sync_sys);
      if (!rst && dut.token_valid)
         $display("UPDATE scan=%09x t=%0t", dut.scan_shift_user1, $time);
   end

   always #19 sys_clk = !sys_clk; // 55.56 MHz
   always @(posedge tck) tap_tdi <= tdi; // GW_JTAG TDI output register.
   always @(negedge tck) tdo_pad <= tdo; // Model GW_JTAG sampling user TDO.
   initial begin
      #3;
      forever #500 tck = !tck; // 2.5 MHz, asynchronous phase to sys_clk
   end

   jtag_user1_word_loader_sync_ip #(
`ifdef FAZY_CHECK_BOUNDS
      .BOUNDS_CHECK(1),
`endif
      .MEM_BYTES(12292), .WORD_ADDR_WIDTH(12), .USER2_COMPACT(1),
      .USER2_SCAN_WIDTH(USER2_SCAN_WIDTH), .USER2_SYS_SYNC(USER2_SYS_SYNC), .DEBUG_TRACE(USER2_SCAN_WIDTH == 33)) dut (
      .i_sys_clk(sys_clk), .i_rst(rst), .i_jtag_tck(tck),
      .i_jtag_tdi(tap_tdi), .i_jtag_capture_shift(capture_shift),
      .i_jtag_update(update), .i_jtag_user1(user1), .i_jtag_user2(user2),
      .i_debug_pc(use_cpu_debug ? cpu_pc : 32'h81234567),
      .i_debug_mailbox(use_cpu_debug ? cpu_mailbox : 40'h7a12345678),
      .o_jtag_tdo(tdo), .o_wb_adr(wb_adr), .o_wb_dat(wb_dat),
      .o_wb_sel(wb_sel), .o_wb_we(wb_we), .o_wb_cyc(wb_cyc),
      .i_wb_rdt(wb_rdt), .i_wb_ack(wb_ack), .i_wb_error(1'b0),
      .o_serv_hold(hold), .o_status(status)
   );

   reg ack_q = 1'b0;
   always @(posedge sys_clk) ack_q <= !rst && hold && wb_cyc && !ack_stall;
   assign wb_ack = ack_q && wb_cyc && !ack_stall;
   MuraxJtag ram (
      .io_asyncReset(rst | hold), .io_mainClk(sys_clk), .io_loaderHold(hold),
      .io_loaderCyc(wb_cyc && !ack_stall), .io_loaderWe(wb_we),
      .io_loaderAdr(wb_adr), .io_loaderDat(wb_dat), .io_loaderSel(wb_sel),
      .io_loaderRdt(wb_rdt), .io_debugPc(cpu_pc), .io_debugMailbox(cpu_mailbox), .io_jtag_tms(1'b0),
      .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0), .io_jtag_tdo(),
      .io_gpioA_read(32'd0), .io_gpioA_write(gpio_out), .io_gpioA_writeEnable()
   );

   task scan_user1;
      input [32:0] token;
      output [32:0] tdo_word;
      begin
         @(negedge tck);
         capture_shift = 1'b0;
         update = 1'b0;
         user1 = 1'b1;
         user2 = 1'b0;
         tdi = 1'b0;
         if (capture_before != 0) capture_shift = 1'b1;
         @(posedge tck); // TAP enters Capture-DR; GW_JTAG qualifier rises after this edge.
         if (capture_before == 0 && capture_late == 0)
            #(capture_delay_ns) capture_shift = 1'b1;
         @(negedge tck);
         @(posedge tck); // Capture-DR -> Shift-DR boundary; no data bit shifts here.
         // 板上 34-bit 补前导位才能接收完整 token，模拟合并信号晚一个 TCK 可见。
         if (capture_before == 0 && capture_late != 0)
            #(capture_delay_ns) capture_shift = 1'b1;
         for (bit_index = 0; bit_index < 33; bit_index = bit_index + 1) begin
            @(negedge tck);
            tdi = token[bit_index];
            @(posedge tck); // 主机在上升沿采 TDO；用户下降事件随后接收 TDI。
            tdo_word[bit_index] = tdo_pad;
            if (bit_index == 32 && deassert_mode == 1) begin
               #1 capture_shift = 1'b0;
            end
         end
         @(negedge tck);
         if (deassert_mode == 0) capture_shift = 1'b0;
         update = 1'b0;
         @(posedge tck); // Exit1-DR -> Update-DR
         if (deassert_mode == 2) begin
            // Deliberately invalid stimulus: hold the Shift qualifier until
            // after the Exit1-DR -> Update-DR edge. This is a fault injection,
            // not a supported GW_JTAG timing target.
            #1 capture_shift = 1'b0;
         end
         #1 update = 1'b1;
         @(posedge tck); // Update-DR -> Run-Test/Idle
         #1 update = 1'b0;
         repeat (2) @(posedge tck); // Idle/CDC settling
         $display("SCAN sent=%09x shifted=%09x tdi=%b adr=%08x rdata=%08x tdo=%09x",
                  token, dut.scan_shift_user1, tap_tdi, wb_adr, dut.read_data,
                  tdo_word);
         if (dut.scan_phase !== dut.SCAN_IDLE)
            $fatal(1, "USER1 frame did not return idle");
         if (expect_drop) begin
            if (dut.scan_shift_user1 !== held_token)
               $fatal(1, "busy scan changed held token: expected %09x got %09x", held_token, dut.scan_shift_user1);
         end else if (!((token[32] && token[31:24] == 8'h03) ||
                        (!token[32] && dut.read_mode)) &&
                      dut.scan_shift_user1 !== token)
            $fatal(1, "Update scan buffer mismatch: sent %09x got %09x", token, dut.scan_shift_user1);
      end
   endtask

   task wait_idle;
      begin
         cycles = 0;
         while (status[3] && cycles < 100) begin
            @(posedge sys_clk);
            cycles = cycles + 1;
         end
         if (status[3]) $fatal(1, "sync loader BUSY did not clear");
      end
   endtask

   task capture_user2_diagnostic;
      output [79:0] captured;
      integer sample_index;
      begin
         @(negedge tck);
         update = 1'b0;
         user1 = 1'b0;
         user2 = 1'b1;
         capture_shift = 1'b0;
         tdi = 1'b0;
         repeat (3) @(posedge tck); // Let the original status synchronizer settle.
         @(negedge tck);
         @(posedge tck); // TAP enters Capture-DR.
         @(negedge tck);
         @(posedge tck); // TAP enters Shift-DR; qualifier becomes visible after this edge.
         #1 capture_shift = 1'b1;
         captured = 80'd0;
         for (sample_index = 0; sample_index < USER2_SCAN_WIDTH; sample_index = sample_index + 1) begin
            @(negedge tck);
            tdi = 1'b0;
            @(posedge tck);
            captured[sample_index] = tdo_pad;
         end
         @(negedge tck);
         capture_shift = 1'b0;
         @(posedge tck);
         $display("USER2_SERIAL status_tck=%02x sampled=%09x t=%0t",
                  dut.o_status, captured, $time);
         user2 = 1'b0;
         user1 = 1'b1;
      end
   endtask

   initial begin
      if (!$value$plusargs("capture_delay_ns=%d", capture_delay_ns)) begin end
      if (!$value$plusargs("capture_late=%d", capture_late)) begin end
      if (!$value$plusargs("capture_before=%d", capture_before)) begin end
      if (!$value$plusargs("deassert_mode=%d", deassert_mode)) begin end
      repeat (8) @(posedge sys_clk);
      rst = 1'b0;
      repeat (8) @(posedge sys_clk);

      if (RAM_RESULTS) begin
         scan_user1({1'b1, 8'h04, 24'd0}, sampled); // HOLD
         wait_idle();
         if (!hold) $fatal(1, "HOLD failed");
         scan_user1({1'b1, 8'h01, 24'd0}, sampled); // program address
         scan_user1({1'b1, 8'h02, 24'd0}, sampled); // WRITE
         scan_user1({1'b0, 32'h000022b7}, sampled); // lui x5, 0x2
         scan_user1({1'b0, 32'h80000337}, sampled); // lui x6, 0x80000
         scan_user1({1'b0, 32'h07b00393}, sampled); // addi x7, x0, 123
         scan_user1({1'b0, 32'h0072a223}, sampled); // sw x7, 4(x5)
         scan_user1({1'b0, 32'h0002a423}, sampled); // sw x0, 8(x5)
         scan_user1({1'b0, 32'h0062a023}, sampled); // sw x6, 0(x5)
         scan_user1({1'b0, 32'h0000006f}, sampled); // loop
         scan_user1({1'b1, 8'h05, 24'd0}, sampled); // RESUME
         repeat (2000) @(posedge sys_clk);
         scan_user1({1'b1, 8'h04, 24'd0}, sampled); // HOLD after completion
         wait_idle();
         if (!hold) $fatal(1, "final HOLD failed");
         scan_user1({1'b1, 8'h01, 24'h002000}, sampled);
         scan_user1({1'b1, 8'h03, 24'd0}, sampled);
         scan_user1({1'b0, 32'd0}, sampled);
         if (sampled[31:0] !== 32'h80000000) $fatal(1, "status read %h", sampled);
         scan_user1({1'b0, 32'd0}, sampled);
         if (sampled[31:0] !== 32'd123) $fatal(1, "cycles read %h", sampled);
         scan_user1({1'b1, 8'h06, 24'd0}, sampled);
         if (sampled[31:0] !== 32'd0) $fatal(1, "detail read %h", sampled);
         $display("PASS USER1 CPU result RAM read after HOLD");
         $finish;
      end

      scan_user1({1'b1, 8'h04, 24'd0}, sampled); // HOLD
      wait_idle();
      if (!hold) $fatal(1, "HOLD command not received");
      if (USER2_SCAN_WIDTH == 33 && !status[7]) $fatal(1, "first USER1 Update event was not traced");
      capture_user2_diagnostic(debug_sample);
      capture_user2_diagnostic(debug_sample);
      if (USER2_SCAN_WIDTH > 8 && debug_sample[39:8] !== 32'h81234567) $fatal(1, "PC snapshot mismatch %08x", debug_sample[39:8]);
      if (USER2_SCAN_WIDTH > 8 && debug_sample[79:40] !== 40'h7a12345678) $fatal(1, "Mailbox snapshot mismatch");
      if (debug_sample[0] !== 1'b0) $fatal(1, "USER2 first bit expected zero");
      if (!debug_sample[4])
         $fatal(1, "async USER2 did not report SERV HOLD: got %02x", debug_sample[7:0]);
      scan_user1({1'b1, 8'h02, 24'd0}, sampled); // WRITE mode
      if (!status[5]) $fatal(1, "WRITE mode command not received");
      if (USER2_SCAN_WIDTH == 33 && status[7]) $fatal(1, "second USER1 Update event was not traced");
      scan_user1({1'b1, 8'h04, 24'd0}, sampled); // Exit WRITE mode; remain held.
      if (status[5]) $fatal(1, "HOLD did not clear WRITE mode");
      if (USER2_SCAN_WIDTH == 33 && !status[7]) $fatal(1, "third USER1 Update event was not traced");
      // Initialize the data RAM through the actual USER1 loader.
      scan_user1({1'b1, 8'h01, 24'h002000}, sampled);
      scan_user1({1'b1, 8'h02, 24'd0}, sampled);
      scan_user1({1'b0, 32'hA55AC33C}, sampled);
      scan_user1({1'b0, 32'h12345678}, sampled);
      scan_user1({1'b1, 8'h04, 24'd0}, sampled);
      scan_user1({1'b1, 8'h01, 24'h002000}, sampled); // SET_ADDR data word 0
      scan_user1({1'b1, 8'h03, 24'd0}, sampled); // READ word 0
      if (wb_adr !== 32'h00002000 ||
          !dut.ram_controller.read_address_increment_pending)
         $fatal(1, "READ ACK advanced the address before a Capture consumed word 0");
      scan_user1({1'b0, 32'd0}, sampled); // continuation returns word 0
      if (sampled[31:0] !== 32'hA55AC33C)
         $fatal(1, "word 0 mismatch: got %08x", sampled[31:0]);
      if (wb_adr !== 32'h00002004 ||
          !dut.ram_controller.read_address_increment_pending)
         $fatal(1, "Capture did not consume word 0 and advance to word 1");
      scan_user1({1'b1, 8'h06, 24'd0}, sampled); // END returns word 1
      if (sampled[31:0] !== 32'h12345678)
         $fatal(1, "word 1 mismatch: got %08x", sampled[31:0]);
      if (wb_adr !== 32'h00002008 ||
          dut.ram_controller.read_address_increment_pending)
         $fatal(1, "READ_DATA_END Capture did not consume word 1 exactly once");
      wait_idle();
      if (status[6]) $fatal(1, "READ mode was not cleared by END");

      // Keep the write outstanding. A later RESUME frame must be dropped,
      // preserve the write payload, and leave SERV held until ACK is released.
      scan_user1({1'b1, 8'h01, 24'h002040}, sampled);
      scan_user1({1'b1, 8'h02, 24'd0}, sampled);
      ack_stall = 1'b1;
      scan_user1({1'b0, 32'hC001CAFE}, sampled);
      held_token = dut.scan_shift_user1;
      if (!wb_cyc || wb_dat !== 32'hC001CAFE || wb_adr !== 32'h00002040)
         $fatal(1, "delayed request was not active with expected data/address");
      expect_drop = 1'b1;
      scan_user1({1'b1, 8'h05, 24'd0}, sampled);
      expect_drop = 1'b0;
      if (!wb_cyc || wb_dat !== 32'hC001CAFE || wb_adr !== 32'h00002040)
         $fatal(1, "busy scan changed the outstanding Wishbone request");
      if (!hold || !status[0])
         $fatal(1, "busy RESUME was not dropped with SERV held and OVERFLOW set");
      capture_user2_diagnostic(debug_sample);
      if (debug_sample[0] !== 1'b1) $fatal(1, "USER2 first bit expected overflow");
      if (USER2_SCAN_WIDTH > 8 && debug_sample[79:8] !== {40'h7a12345678, 32'h81234567})
         $fatal(1, "USER2 payload mismatch");
`ifdef JTAG_ACK_DURING_DROP
      // ACK may arrive after Capture and before the first falling edge.
      // The rejected frame must stay dropped through Update.
      expect_drop = 1'b1;
      fork
         begin
            wait (dut.scan_phase == dut.SCAN_DROP);
            ack_stall = 1'b0;
         end
         begin
            scan_user1({1'b1, 8'h05, 24'd0}, sampled);
         end
      join
      expect_drop = 1'b0;
      if (!hold || wb_cyc || !status[0])
         $fatal(1, "ACK during Capture accepted a rejected frame");
      $display("PASS ACK during dropped USER1 frame");
`endif
      ack_stall = 1'b0;
      wait_idle();
      scan_user1({1'b1, 8'h01, 24'h002040}, sampled);
      scan_user1({1'b1, 8'h03, 24'd0}, sampled);
      scan_user1({1'b1, 8'h06, 24'd0}, sampled);
      if (sampled[31:0] !== 32'hC001CAFE)
         $fatal(1, "held token was not committed after ACK release");
      wait_idle();

      // Exercise the narrowed address register and invalid address detection.
      scan_user1({1'b1, 8'h01, 24'h004000}, sampled);
`ifdef FAZY_NO_BOUNDS
      if (status[1] || wb_adr !== 0) $fatal(1, "High address did not wrap");
`else
      if (!status[1]) $fatal(1, "High address was not rejected");
`endif
      scan_user1({1'b1, 8'h04, 24'd0}, sampled);
      scan_user1({1'b1, 8'h01, 24'h002001}, sampled);
      if (!status[1]) $fatal(1, "Unaligned address was not rejected");
      scan_user1({1'b1, 8'h04, 24'd0}, sampled);
      scan_user1({1'b1, 8'h01, 24'h002ffc}, sampled);
      scan_user1({1'b1, 8'h02, 24'd0}, sampled);
      scan_user1({1'b0, 32'hfeedbeef}, sampled);
      scan_user1({1'b1, 8'h01, 24'h002ffc}, sampled);
      scan_user1({1'b1, 8'h03, 24'd0}, sampled);
      scan_user1({1'b1, 8'h06, 24'd0}, sampled);
      if (sampled[31:0] !== 32'hfeedbeef) $fatal(1, "Last RAM word mismatch");
      wait_idle();
      $display("PASS USER2 status and USER1 address boundaries");
      $finish;
   end
endmodule
`default_nettype wire
