
`timescale 1ns/1ps

module uart_tx_tb;

    reg clk = 0;
    reg rst = 1;
    reg tx_start = 0;
    reg [7:0] tx_data = 8'hA5;
    reg [15:0] baud_div = 16'd8;

    wire tx;
    wire tx_busy;
    wire tx_done;

    uart_tx dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .baud_div(baud_div),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        #20;
        rst = 0;

        @(negedge clk);
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(tx_done);
        #10;

        if (tx !== 1'b1)
            $display("FAIL: TX did not return to idle");

        else
            $display("TX test completed");

        $finish;
    end

endmodule
