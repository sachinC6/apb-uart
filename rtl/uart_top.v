
module uart_top #(
    parameter FIFO_DEPTH = 16
)(
    input wire clk,
    input wire rst,

    input wire tx_wr_en,
    input wire [7:0] tx_wr_data,

    input wire rx_rd_en,

    input wire tx_enable,
    input wire rx_enable,
    input wire [15:0] baud_div,

    input wire uart_rx_pin,
    output wire uart_tx_pin,

    output wire tx_full,
    output wire tx_empty,
    output wire rx_full,
    output wire rx_empty,
    output wire tx_busy,

    output wire [7:0] rx_data,
    output wire [4:0] status,

    output reg framing_error,
    output reg rx_overflow
);

    wire [7:0] tx_fifo_data;
    wire [7:0] received_data;
    wire rx_valid;
    wire tx_done;

    wire tx_start;
    wire tx_fifo_rd;

    wire [($clog2(FIFO_DEPTH+1))-1:0] tx_count;
    wire [($clog2(FIFO_DEPTH+1))-1:0] rx_count;

    assign tx_start = tx_enable && !tx_empty && !tx_busy;
    assign tx_fifo_rd = tx_start;

    sync_fifo #(
        .DATA_WIDTH(8),
        .DEPTH(FIFO_DEPTH)
    ) tx_fifo (
        .clk(clk),
        .rst(rst),
        .wr_en(tx_wr_en),
        .rd_en(tx_fifo_rd),
        .wr_data(tx_wr_data),
        .rd_data(tx_fifo_data),
        .full(tx_full),
        .empty(tx_empty),
        .count(tx_count)
    );

    uart_tx transmitter (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_fifo_data),
        .baud_div(baud_div),
        .tx(uart_tx_pin),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    uart_rx receiver (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx_pin),
        .baud_div(baud_div),
        .rx_data(received_data),
        .rx_valid(rx_valid),
        .framing_error()
    );

    sync_fifo #(
        .DATA_WIDTH(8),
        .DEPTH(FIFO_DEPTH)
    ) rx_fifo (
        .clk(clk),
        .rst(rst),
        .wr_en(rx_valid && rx_enable && !rx_full),
        .rd_en(rx_rd_en),
        .wr_data(received_data),
        .rd_data(rx_data),
        .full(rx_full),
        .empty(rx_empty),
        .count(rx_count)
    );

    assign status = {
        tx_busy,
        rx_empty,
        rx_full,
        tx_empty,
        tx_full
    };

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            framing_error <= 0;
            rx_overflow <= 0;
        end else begin
            if (rx_valid && !rx_enable)
                rx_overflow <= rx_overflow;

            if (rx_valid && rx_full)
                rx_overflow <= 1'b1;
        end
    end

endmodule
