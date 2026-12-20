`default_nettype none

// Tang Nano 4K board integration. JTAG is on the dedicated Gowin TAP pins.
module murax_tangnano4k_jtag (
    input wire clk27M,
    input wire reset_n,
    input wire tck_pad_i,
    input wire tms_pad_i,
    input wire tdi_pad_i,
    output wire tdo_pad_o,
    output wire LED
);
    // 27 MHz input, 20.25 MHz PLL output.
    wire sys_clk, pll_lock;
    PLLVR pll_inst (
        .CLKOUT(sys_clk), .LOCK(pll_lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3(),
        .RESET(1'b0), .RESET_P(1'b0), .CLKIN(clk27M), .CLKFB(1'b0),
        .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0),
        .DUTYDA(4'b0), .FDLY(4'b0), .VREN(1'b1)
    );
    defparam pll_inst.FCLKIN = "27";
    defparam pll_inst.DYN_IDIV_SEL = "false";
    defparam pll_inst.IDIV_SEL = 3;
    defparam pll_inst.DYN_FBDIV_SEL = "false";
    defparam pll_inst.FBDIV_SEL = 2;
    defparam pll_inst.DYN_ODIV_SEL = "false";
    defparam pll_inst.ODIV_SEL = 32;
    defparam pll_inst.CLKFB_SEL = "internal";

    wire tap_tck, tap_tdi, tap_shift, tap_update, tap_user1, tap_user2, tap_tdo;
    wire hold_soc;
    wire [31:0] loader_adr, loader_dat, loader_rdt, debug_pc;
    wire gpio_write;
    wire [39:0] debug_mailbox;
    wire [3:0] loader_sel;
    wire loader_we, loader_cyc, loader_ack, loader_error;
    wire [7:0] loader_status;
    reg [1:0] reset_sync = 2'b00;
    always @(posedge sys_clk or negedge reset_n) begin
        if (!reset_n || !pll_lock) reset_sync <= 2'b00;
        else reset_sync <= {reset_sync[0], 1'b1};
    end
    wire sys_rst = !reset_sync[1];

    GW_JTAG tap (
        .tck_pad_i(tck_pad_i), .tms_pad_i(tms_pad_i), .tdi_pad_i(tdi_pad_i),
        .tdo_pad_o(tdo_pad_o), .tck_o(tap_tck), .tdi_o(tap_tdi),
        .test_logic_reset_o(), .run_test_idle_er1_o(), .run_test_idle_er2_o(),
        .shift_dr_capture_dr_o(tap_shift), .pause_dr_o(), .update_dr_o(tap_update),
        .enable_er1_o(tap_user1), .enable_er2_o(tap_user2),
        .tdo_er1_i(tap_tdo), .tdo_er2_i(tap_tdo)
    );

    jtag_user1_word_loader_sync_ip #(.MEM_BYTES(12292), .WORD_ADDR_WIDTH(16),
        .USER2_SCAN_WIDTH(32), .USER2_SYS_SYNC(1), .USER2_COMPACT(1)) loader (
        .i_sys_clk(sys_clk), .i_rst(sys_rst), .i_jtag_tck(tap_tck), .i_jtag_tdi(tap_tdi),
        .i_jtag_capture_shift(tap_shift), .i_jtag_update(tap_update),
        .i_jtag_user1(tap_user1), .i_jtag_user2(tap_user2), .i_debug_pc(debug_pc),
        .i_debug_mailbox(debug_mailbox),
        .o_jtag_tdo(tap_tdo), .o_wb_adr(loader_adr), .o_wb_dat(loader_dat),
        .o_wb_sel(loader_sel), .o_wb_we(loader_we), .o_wb_cyc(loader_cyc),
        .i_wb_rdt(loader_rdt), .i_wb_ack(loader_ack), .i_wb_error(loader_error),
        .o_serv_hold(hold_soc), .o_status(loader_status)
    );

    wire ram_address_valid = loader_adr < 32'd12288 && loader_adr[1:0] == 2'b00;
    wire mailbox_read = loader_adr == 32'h00003000 && !loader_we;
    wire access_valid = (hold_soc && ram_address_valid) || mailbox_read;
    wire [31:0] loader_ram_rdt;
    assign loader_rdt = mailbox_read ? debug_mailbox[31:0] : loader_ram_rdt;
    reg loader_ack_q = 1'b0;
    always @(posedge sys_clk) begin
        if (sys_rst) loader_ack_q <= 1'b0;
        else loader_ack_q <= loader_cyc && access_valid;
    end
    assign loader_ack = loader_ack_q && loader_cyc && access_valid;
    assign loader_error = loader_cyc && !access_valid;

    MuraxJtag murax (
        .io_asyncReset(sys_rst | hold_soc), .io_mainClk(sys_clk),
        .io_loaderHold(hold_soc), .io_loaderCyc(loader_cyc && hold_soc && ram_address_valid), .io_loaderWe(loader_we),
        .io_loaderAdr(loader_adr), .io_loaderDat(loader_dat), .io_loaderSel(loader_sel),
        .io_loaderRdt(loader_ram_rdt), .io_debugPc(debug_pc), .io_debugMailbox(debug_mailbox),
        .io_jtag_tck(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tms(1'b0), .io_jtag_tdo(),
        .io_gpioA_read(1'b0), .io_gpioA_write(gpio_write), .io_gpioA_writeEnable()
    );
    assign LED = ~gpio_write;
endmodule

`default_nettype wire
