module murax_tangnano4k (
    input  wire clk27M,
    input  wire reset_n,
    input  wire UART_RXD,
    output wire UART_TXD,
    output wire LED
);

    wire [31:0] gpio_read;
    wire [31:0] gpio_write;
    wire [31:0] gpio_write_enable;

    assign gpio_read = 32'b0;
    assign LED = ~gpio_write[0];

    Murax murax (
        .io_asyncReset(~reset_n),
        .io_mainClk(clk27M),
        .io_jtag_tck(1'b0),
        .io_jtag_tdi(1'b0),
        .io_jtag_tdo(),
        .io_jtag_tms(1'b0),
        .io_gpioA_read(gpio_read),
        .io_gpioA_write(gpio_write),
        .io_gpioA_writeEnable(gpio_write_enable),
        .io_uart_txd(UART_TXD),
        .io_uart_rxd(UART_RXD)
    );

endmodule
