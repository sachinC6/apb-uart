
module apb_uart #(
    parameter FIFO_DEPTH = 16
)(
    input wire PCLK,
    input wire PRESETn,

    input wire PSEL,
    input wire PENABLE,
    input wire PWRITE,
    input wire [31:0] PADDR,
    input wire [31:0] PWDATA,

    output wire PREADY,
    output wire PSLVERR,
    output wire [31:0] PRDATA,

    input wire uart_rx,
    output wire uart_tx
);

    wire tx_wr_en;
    wire [7:0] tx_wr_data;
    wire rx_rd_en;

    wire tx_full;
    wire tx_empty;
    wire rx_full;
    wire rx_empty;
    wire tx_busy;

    wire [7:0] rx_data;
    wire [4:0] status;

    wire tx_enable;
    wire rx_enable;
    wire [15:0] baud_div;

    wire framing_error;
    wire rx_overflow;

    uart_top #(
        .FIFO_DEPTH(FIFO_DEPTH)
    ) uart_core (
        .clk(PCLK),
        .rst(!PRESETn),

        .tx_wr_en(tx_wr_en),
        .tx_wr_data(tx_wr_data),
        .rx_rd_en(rx_rd_en),

        .tx_enable(tx_enable),
        .rx_enable(rx_enable),
        .baud_div(baud_div),

        .uart_rx_pin(uart_rx),
        .uart_tx_pin(uart_tx),

        .tx_full(tx_full),
        .tx_empty(tx_empty),
        .rx_full(rx_full),
        .rx_empty(rx_empty),
        .tx_busy(tx_busy),

        .rx_data(rx_data),
        .status(status),

        .framing_error(framing_error),
        .rx_overflow(rx_overflow)
    );

    apb_slave register_interface (
        .PCLK(PCLK),
        .PRESETn(PRESETn),

        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),

        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .PRDATA(PRDATA),

        .tx_wr_en(tx_wr_en),
        .tx_wr_data(tx_wr_data),
        .tx_full(tx_full),
        .tx_empty(tx_empty),

        .rx_rd_en(rx_rd_en),
        .rx_data(rx_data),
        .rx_full(rx_full),
        .rx_empty(rx_empty),
        .tx_busy(tx_busy),

        .tx_enable(tx_enable),
        .rx_enable(rx_enable),
        .baud_div(baud_div),

        .framing_error(framing_error),
        .rx_overflow(rx_overflow)
    );

endmodule
