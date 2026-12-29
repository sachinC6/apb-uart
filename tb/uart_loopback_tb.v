`timescale 1ns/1ps
module uart_loopback_tb;
    reg clk = 0, rst_n = 0, tx_start = 0;
    reg [15:0] baud_div = 16;
    reg [7:0] tx_data = 0, last;
    wire line, tx_busy, rx_valid, frame_error;
    wire [7:0] rx_data;
    integer i, count = 0, errors = 0;

    uart_tx u_tx (.clk(clk), .rst_n(rst_n), .baud_div(baud_div),
        .tx_start(tx_start), .tx_data(tx_data), .tx(line), .tx_busy(tx_busy));

    uart_rx u_rx (.clk(clk), .rst_n(rst_n), .baud_div(baud_div), .rx(line),
        .rx_data(rx_data), .rx_valid(rx_valid), .frame_error(frame_error));

    always #5 clk = ~clk;

    always @(negedge clk) begin
        if (rx_valid === 1'b1) begin count = count + 1; last = rx_data; end
        if (frame_error === 1'b1) errors = errors + 1;
    end

    initial begin
        repeat (3) @(negedge clk); rst_n = 1;
        for (i = 0; i < 256; i = i + 1) begin
            wait (!tx_busy);
            @(negedge clk); tx_data = i; tx_start = 1;
            @(negedge clk); tx_start = 0;
            wait (count == i + 1);
            if (last !== i[7:0]) errors = errors + 1;
        end
        if (errors == 0) $display("PASS: 256 bytes");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        #1000000; $display("FAIL: timeout"); $finish;
    end
endmodule
