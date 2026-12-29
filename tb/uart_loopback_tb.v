`timescale 1ns/1ps
module uart_loopback_tb;
    reg clk = 0, rst = 1, tx_start = 0;
    reg [7:0] tx_data = 8'h5A;
    reg [15:0] baud_div = 16;
    wire tx, tx_busy, tx_done;
    wire [7:0] rx_data;
    wire rx_valid, framing_error;

    uart_tx transmitter (
        .clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data),
        .baud_div(baud_div), .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done)
    );
    uart_rx receiver (
        .clk(clk), .rst(rst), .rx(tx), .baud_div(baud_div),
        .rx_data(rx_data), .rx_valid(rx_valid), .framing_error(framing_error)
    );
    always #5 clk = ~clk;

    initial begin
        repeat (3) @(negedge clk);
        rst = 0;
        repeat (2) @(negedge clk);
        tx_start = 1;
        @(negedge clk); tx_start = 0;
        wait(rx_valid);
        #1;
        if (rx_data !== tx_data) $fatal(1, "Loopback mismatch: sent %h got %h", tx_data, rx_data);
        if (framing_error) $fatal(1, "Unexpected framing error");
        $display("UART LOOPBACK TEST PASS");
        $finish;
    end
    initial begin
        #100000; $fatal(1, "UART LOOPBACK TEST TIMEOUT");
    end
endmodule
