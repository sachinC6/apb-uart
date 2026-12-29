
`timescale 1ns/1ps

module apb_uart_tb;

    reg PCLK = 0;
    reg PRESETn = 0;

    reg PSEL = 0;
    reg PENABLE = 0;
    reg PWRITE = 0;
    reg [31:0] PADDR = 0;
    reg [31:0] PWDATA = 0;

    wire PREADY;
    wire PSLVERR;
    wire [31:0] PRDATA;

    reg uart_rx = 1;
    wire uart_tx;

    apb_uart dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .PRDATA(PRDATA),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx)
    );

    always #5 PCLK = ~PCLK;

    task apb_write;
        input [31:0] address;
        input [31:0] data;
        begin
            @(negedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 1;
            PADDR = address;
            PWDATA = data;

            @(negedge PCLK);
            PENABLE = 1;

            @(negedge PCLK);
            PSEL = 0;
            PENABLE = 0;
            PWRITE = 0;
        end
    endtask

    task apb_read;
        input [31:0] address;
        begin
            @(negedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 0;
            PADDR = address;

            @(negedge PCLK);
            PENABLE = 1;

            @(negedge PCLK);
            if (PREADY)
                $display("APB READ %h = %h", address, PRDATA);
            else
                $display("APB READ NOT READY");

            PSEL = 0;
            PENABLE = 0;
        end
    endtask

    initial begin
        $dumpfile("apb_uart.vcd");
        $dumpvars(0, apb_uart_tb);

        #30 PRESETn = 1;

        apb_write(32'h10, 32'd16);
        apb_write(32'h0C, 32'h00000003);

        apb_read(32'h0C);
        apb_read(32'h08);

        apb_write(32'h00, 32'h000000A5);

        #3000;

        $display("APB UART BASIC TEST COMPLETED");

        $finish;
    end

endmodule
