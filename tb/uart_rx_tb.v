
`timescale 1ns/1ps

module uart_rx_tb;

    reg clk = 0;
    reg rst = 1;
    reg rx = 1;
    reg [15:0] baud_div = 16;

    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    integer good = 0;
    integer bad = 0;
    integer errors = 0;

    reg [7:0] last = 0;

    uart_rx dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .baud_div(baud_div),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    always #5 clk = ~clk;

    always @(negedge clk) begin
        if (rx_valid === 1'b1) begin
            good = good + 1;
            last = rx_data;
        end

        if (framing_error === 1'b1)
            bad = bad + 1;
    end

    task send;
        input [7:0] data;
        input stop_bit;
        reg [9:0] frame;
        integer i;
        begin
            frame = {stop_bit, data, 1'b0};

            for (i = 0; i < 10; i = i + 1) begin
                @(negedge clk);
                rx = frame[i];
                repeat (baud_div) @(negedge clk);
            end

            rx = 1'b1;
            repeat (2 * baud_div) @(negedge clk);
        end
    endtask

    task check;
        input integer expected_good;
        input integer expected_bad;
        input [7:0] expected_data;
        begin
            if (good !== expected_good ||
                bad !== expected_bad ||
                last !== expected_data) begin

                $display("FAIL: good=%0d bad=%0d data=%h",
                         good, bad, last);
                errors = errors + 1;
            end else begin
                $display("PASS: good=%0d bad=%0d data=%h",
                         good, bad, last);
            end
        end
    endtask

    initial begin
        $display("================================");
        $display("       UART RX TESTBENCH");
        $display("================================");

        repeat (3) @(negedge clk);
        rst = 0;

        send(8'hA5, 1'b1);
        check(1, 0, 8'hA5);

        send(8'h00, 1'b1);
        check(2, 0, 8'h00);

        send(8'h3C, 1'b0);
        check(2, 1, 8'h00);

        send(8'hFF, 1'b1);
        check(3, 1, 8'hFF);

        if (errors == 0)
            $display("ALL UART RX TESTS PASSED");
        else
            $display("UART RX TESTS FAILED: %0d errors", errors);

        $finish;
    end

    initial begin
        #100000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
