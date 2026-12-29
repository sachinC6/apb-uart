
`timescale 1ns/1ps

module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 4;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] wr_data;

    wire [DATA_WIDTH-1:0] rd_data;
    wire full;
    wire empty;

    integer errors;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task write_data;
        input [DATA_WIDTH-1:0] data;
        begin
            @(negedge clk);
            wr_data = data;
            wr_en = 1;
            rd_en = 0;

            @(negedge clk);
            wr_en = 0;
        end
    endtask

    task read_data;
        input [DATA_WIDTH-1:0] expected;
        begin
            @(negedge clk);

            if (empty) begin
                $display("ERROR: FIFO empty before read");
                errors = errors + 1;
            end
            else if (rd_data !== expected) begin
                $display("ERROR: Expected %h, got %h",
                         expected, rd_data);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Read data = %h", rd_data);
            end

            rd_en = 1;
            wr_en = 0;

            @(negedge clk);
            rd_en = 0;
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        wr_data = 0;
        errors = 0;

        $display("--------------------------------");
        $display("      SYNCHRONOUS FIFO TEST");
        $display("--------------------------------");

        // Reset test
        repeat (2) @(negedge clk);
        rst = 0;

        if (empty !== 1'b1) begin
            $display("ERROR: FIFO should be empty after reset");
            errors = errors + 1;
        end
        else begin
            $display("PASS: FIFO reset");
        end

        // Write test
        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);

        if (full !== 1'b1) begin
            $display("ERROR: FIFO should be full");
            errors = errors + 1;
        end
        else begin
            $display("PASS: FIFO full detection");
        end

        // Read test - verify FIFO order
        read_data(8'h11);
        read_data(8'h22);
        read_data(8'h33);
        read_data(8'h44);

        if (empty !== 1'b1) begin
            $display("ERROR: FIFO should be empty");
            errors = errors + 1;
        end
        else begin
            $display("PASS: FIFO empty detection");
        end

        // Final result
        $display("--------------------------------");

        if (errors == 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        #20;
        $finish;
    end

endmodule
