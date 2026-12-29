
`timescale 1ns/1ps

module uart_loopback_tb;

    reg clk = 0;
    reg rst = 1;

    reg tx_start = 0;
    reg [7:0] tx_data = 8'h5A;
    reg [15:0] baud_div = 16'd16;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    uart_tx transmitter (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .baud_div(baud_div),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    uart_rx receiver (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .baud_div(baud_div),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, uart_loopback_tb);

        #30 rst = 0;

        @(negedge clk);
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(rx_valid);
        #1;

        if (rx_data == 8'h5A)
            $display("UART LOOPBACK TEST PASS");
        else
            $display("UART LOOPBACK TEST FAIL: %h", rx_data);

        $finish;
    end

endmodule
