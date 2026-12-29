
`timescale 1ns/1ps

module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 4;

    reg clk;
    reg rst_n;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] wr_data;

    wire [DATA_WIDTH-1:0] rd_data;
    wire full;
    wire empty;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task write_data(input [DATA_WIDTH-1:0] data);
        begin
            @(negedge clk);
            wr_en = 1;
            wr_data = data;

            @(negedge clk);
            wr_en = 0;
        end
    endtask

    task read_data(input [DATA_WIDTH-1:0] expected);
        begin
            @(negedge clk);

            if (empty)
                $display("ERROR: FIFO is empty");
            else if (rd_data !== expected)
                $display("ERROR: Expected %h, Got %h",
                         expected, rd_data);
            else
                $display("PASS: Read data = %h", rd_data);

            rd_en = 1;
            @(negedge clk);
            rd_en = 0;
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        wr_data = 0;

        $display("--------------------------------");
        $display("       SYNC FIFO TESTBENCH       ");
        $display("--------------------------------");

        repeat (2) @(negedge clk);
        rst_n = 1;

        if (!empty)
            $display("ERROR: FIFO should be empty after reset");
        else
            $display("PASS: FIFO reset");

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);

        if (!full)
            $display("ERROR: FIFO should be full");
        else
            $display("PASS: FIFO full detection");

        read_data(8'h11);
        read_data(8'h22);
        read_data(8'h33);
        read_data(8'h44);

        if (!empty)
            $display("ERROR: FIFO should be empty");
        else
            $display("PASS: FIFO empty detection");

        $display("--------------------------------");
        $display("       FIFO TEST COMPLETED       ");
        $display("--------------------------------");

        #20;
        $finish;
    end

endmodule
