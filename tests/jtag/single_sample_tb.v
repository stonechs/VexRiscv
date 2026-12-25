`timescale 1ns/1ps
`default_nettype none
// Check the sampled inputs and retained TCK history at system-clock boundaries.
module single_sample_tb;
    reg clk = 0, rst = 1;
    reg tck = 0, tdi = 0, capture_shift = 0, update_dr = 0;
    reg user1 = 0, user2 = 0;
    wire [7:0] status;
    integer checks = 0;
    always #10 clk = !clk;
    jtag_user1_word_loader_sync_ip dut (
        .i_sys_clk(clk), .i_rst(rst), .i_jtag_tck(tck), .i_jtag_tdi(tdi),
        .i_jtag_capture_shift(capture_shift), .i_jtag_update(update_dr),
        .i_jtag_user1(user1), .i_jtag_user2(user2),
        .i_debug_pc(32'd0), .i_debug_mailbox(40'd0),
        .o_jtag_tdo(), .o_wb_adr(), .o_wb_dat(), .o_wb_sel(),
        .o_wb_we(), .o_wb_cyc(), .i_wb_rdt(32'd0),
        .i_wb_ack(1'b0), .i_wb_error(1'b0), .o_serv_hold(), .o_status(status)
    );
    task sample;
        input [5:0] inputs;
        input [1:0] edges;
        begin
            @(negedge clk);
            {tck, tdi, capture_shift, update_dr, user1, user2} = inputs;
            @(posedge clk); #1;
            if ({dut.tck_sync_sys, dut.tdi_sync_sys, dut.capture_shift_sync_sys,
                 dut.update_sync_sys, dut.user1_sync_sys, dut.user2_sync_sys} !== inputs)
                $fatal(1, "Input sample delayed or incorrect: %b", inputs);
            if ({dut.tck_rise_sys, dut.tck_fall_sys} !== edges)
                $fatal(1, "Edge history incorrect: got %b expected %b",
                       {dut.tck_rise_sys, dut.tck_fall_sys}, edges);
            checks = checks + 2;
        end
    endtask
    initial begin
        repeat (3) @(negedge clk);
        rst = 0;
        sample(6'b010101, 2'b00);
        sample(6'b101010, 2'b10);
        sample(6'b111111, 2'b00);
        sample(6'b001010, 2'b01);
        sample(6'b000101, 2'b00);
        sample(6'b100000, 2'b10);
        sample(6'b000000, 2'b01);
        @(negedge clk);
        rst = 1;
        @(posedge clk); #1;
        if ({dut.tck_sync_sys, dut.tck_prev_sys, dut.tdi_sync_sys,
             dut.capture_shift_sync_sys, dut.update_sync_sys,
             dut.user1_sync_sys, dut.user2_sync_sys} !== 7'd0)
            $fatal(1, "Reset failed to clear input history");
        checks = checks + 1;
        $display("PASS single-sample input and edge checks: %0d", checks);
        $finish;
    end
endmodule
`default_nettype wire
