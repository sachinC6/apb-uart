`timescale 1ns/1ps
module uart_rx_tb;
    reg clk = 0, rst_n = 0, rx = 1;
    reg [15:0] baud_div = 16;
    wire [7:0] rx_data;
    wire rx_valid, frame_error;
    integer good = 0, bad = 0, errors = 0;
    reg [7:0] last;

    uart_rx dut (.clk(clk), .rst_n(rst_n), .baud_div(baud_div), .rx(rx),
        .rx_data(rx_data), .rx_valid(rx_valid), .frame_error(frame_error));

    always #5 clk = ~clk;

    always @(negedge clk) begin
        if (rx_valid === 1'b1) begin good = good + 1; last = rx_data; end
        if (frame_error === 1'b1) bad = bad + 1;
    end

    task send(input [7:0] data, input stop);
        reg [9:0] frame;
        integer i;
        begin
            frame = {stop, data, 1'b0};
            for (i = 0; i < 10; i = i + 1) begin
                rx = frame[i];
                repeat (baud_div) @(negedge clk);
            end
            rx = 1;
            repeat (2*baud_div) @(negedge clk);
        end
    endtask

    task check(input integer g, input integer b, input [7:0] data);
        if (good !== g || bad !== b || last !== data) begin
            $display("FAIL good=%0d bad=%0d data=%h", good, bad, last);
            errors = errors + 1;
        end
    endtask

    initial begin
        repeat (3) @(negedge clk); rst_n = 1;
        send(8'hA5, 1); check(1, 0, 8'hA5);
        send(8'h00, 1); check(2, 0, 8'h00);
        send(8'h3C, 0); check(2, 1, 8'h00);  // bad stop bit
        send(8'hFF, 1); check(3, 1, 8'hFF);
        if (errors == 0) $display("PASS");
        else $display("%0d errors", errors);
        $finish;
    end
endmodule
