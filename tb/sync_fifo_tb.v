`timescale 1ns/1ps

module sync_fifo_tb;
    localparam DATA_WIDTH = 8;
    localparam DEPTH = 4;

    reg clk = 0;
    reg rst = 1;
    reg wr_en = 0;
    reg rd_en = 0;
    reg [DATA_WIDTH-1:0] wr_data = 0;
    wire [DATA_WIDTH-1:0] rd_data;
    wire full, empty;
    wire [$clog2(DEPTH+1)-1:0] count;

    integer errors = 0;

    sync_fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
        .wr_data(wr_data), .rd_data(rd_data),
        .full(full), .empty(empty), .count(count)
    );

    always #5 clk = ~clk;

    task write_data(input [7:0] data);
        begin
            @(negedge clk); wr_en = 1; wr_data = data;
            @(negedge clk); wr_en = 0;
        end
    endtask

    task read_data(input [7:0] expected);
        begin
            @(negedge clk);
            if (empty || rd_data !== expected) begin
                $display("FAIL: expected %h, got %h (empty=%b)", expected, rd_data, empty);
                errors = errors + 1;
            end else begin
                $display("PASS: read %h", rd_data);
            end
            rd_en = 1;
            @(negedge clk); rd_en = 0;
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        @(negedge clk);
        if (!empty || count != 0) begin
            $display("FAIL: FIFO reset state"); errors = errors + 1;
        end else $display("PASS: FIFO reset");

        write_data(8'h11); write_data(8'h22);
        write_data(8'h33); write_data(8'h44);
        if (!full || count != DEPTH) begin
            $display("FAIL: full detection"); errors = errors + 1;
        end else $display("PASS: full detection");

        read_data(8'h11); read_data(8'h22);
        read_data(8'h33); read_data(8'h44);
        if (!empty || count != 0) begin
            $display("FAIL: empty detection"); errors = errors + 1;
        end else $display("PASS: empty detection");

        if (errors == 0) $display("SYNC FIFO TEST PASS");
        else $fatal(1, "SYNC FIFO TEST FAILED: %0d errors", errors);
        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "SYNC FIFO TEST TIMEOUT");
    end
endmodule
