`timescale 1ns/1ps
module uart_tx_tb;
    reg clk = 0, rst = 1, tx_start = 0;
    reg [7:0] tx_data = 8'hA5;
    reg [15:0] baud_div = 8;
    wire tx, tx_busy, tx_done;
    integer i;
    reg [7:0] captured;

    uart_tx dut (
        .clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data),
        .baud_div(baud_div), .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done)
    );
    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        repeat (2) @(negedge clk);
        if (tx !== 1'b1) $fatal(1, "TX should idle high");

        tx_start = 1;
        @(negedge clk); tx_start = 0;
        if (tx !== 1'b0) $fatal(1, "Missing start bit");

        repeat (baud_div) @(negedge clk);
        for (i = 0; i < 8; i = i + 1) begin
            if (tx !== tx_data[i])
                $fatal(1, "TX data bit %0d mismatch: got %b expected %b", i, tx, tx_data[i]);
            repeat (baud_div) @(negedge clk);
        end
        if (tx !== 1'b1) $fatal(1, "Missing stop bit");
        wait(tx_done);
        if (tx_busy) $fatal(1, "TX busy should clear after completion");
        $display("UART TX TEST PASS");
        $finish;
    end

    initial begin
        #10000; $fatal(1, "UART TX TEST TIMEOUT");
    end
endmodule
