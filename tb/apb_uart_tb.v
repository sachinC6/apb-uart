`timescale 1ns/1ps
module apb_uart_tb;
    reg PCLK = 0, PRESETn = 0;
    reg PSEL = 0, PENABLE = 0, PWRITE = 0;
    reg [31:0] PADDR = 0, PWDATA = 0;
    wire PREADY, PSLVERR;
    wire [31:0] PRDATA;
    reg uart_rx = 1;
    wire uart_tx;
    integer errors = 0;

    apb_uart dut (
        .PCLK(PCLK), .PRESETn(PRESETn), .PSEL(PSEL), .PENABLE(PENABLE),
        .PWRITE(PWRITE), .PADDR(PADDR), .PWDATA(PWDATA),
        .PREADY(PREADY), .PSLVERR(PSLVERR), .PRDATA(PRDATA),
        .uart_rx(uart_rx), .uart_tx(uart_tx)
    );
    always #5 PCLK = ~PCLK;

    task apb_write(input [31:0] address, input [31:0] data);
        begin
            @(negedge PCLK);
            PSEL = 1; PENABLE = 0; PWRITE = 1; PADDR = address; PWDATA = data;
            @(negedge PCLK); PENABLE = 1;
            @(negedge PCLK);
            if (!PREADY) begin $display("FAIL: APB write not ready"); errors = errors + 1; end
            PSEL = 0; PENABLE = 0; PWRITE = 0;
            @(negedge PCLK);
        end
    endtask

    task apb_read_check(input [31:0] address, input [31:0] expected);
        begin
            @(negedge PCLK);
            PSEL = 1; PENABLE = 0; PWRITE = 0; PADDR = address;
            @(negedge PCLK); PENABLE = 1;
            #1;
            if (!PREADY || PRDATA !== expected) begin
                $display("FAIL: APB read %h got %h expected %h", address, PRDATA, expected);
                errors = errors + 1;
            end else $display("PASS: APB read %h = %h", address, PRDATA);
            @(negedge PCLK); PSEL = 0; PENABLE = 0;
        end
    endtask

    initial begin
        repeat (3) @(negedge PCLK);
        PRESETn = 1;
        repeat (2) @(negedge PCLK);

        apb_read_check(32'h0C, 32'h00000003);
        apb_read_check(32'h10, 32'h00000010);

        apb_write(32'h10, 32'd24);
        apb_read_check(32'h10, 32'd24);

        apb_write(32'h0C, 32'h00000001);
        apb_read_check(32'h0C, 32'h00000001);
        apb_write(32'h0C, 32'h00000003);

        apb_write(32'h00, 32'h000000A5);
        repeat (400) @(negedge PCLK);
        if (uart_tx !== 1'b1) begin
            $display("FAIL: UART TX did not return to idle"); errors = errors + 1;
        end

        if (errors == 0) $display("APB UART TEST PASS");
        else $fatal(1, "APB UART TEST FAILED: %0d errors", errors);
        $finish;
    end

    initial begin
        #100000; $fatal(1, "APB UART TEST TIMEOUT");
    end
endmodule
