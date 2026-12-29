
module apb_slave (
    input wire PCLK,
    input wire PRESETn,

    input wire PSEL,
    input wire PENABLE,
    input wire PWRITE,
    input wire [31:0] PADDR,
    input wire [31:0] PWDATA,

    output wire PREADY,
    output reg PSLVERR,
    output reg [31:0] PRDATA,

    output reg tx_wr_en,
    output reg [7:0] tx_wr_data,
    input wire tx_full,
    input wire tx_empty,

    output reg rx_rd_en,
    input wire [7:0] rx_data,
    input wire rx_full,
    input wire rx_empty,
    input wire tx_busy,

    output reg tx_enable,
    output reg rx_enable,
    output reg [15:0] baud_div,

    input wire framing_error,
    input wire rx_overflow
);

    wire access = PSEL && PENABLE;
    wire write_access = access && PWRITE;
    wire read_access = access && !PWRITE;

    assign PREADY = 1'b1;

    always @(*) begin
        PRDATA = 32'd0;
        rx_rd_en = 1'b0;

        if (read_access) begin
            case (PADDR)
                32'h00: begin
                    PRDATA = 0;
                end

                32'h04: begin
                    PRDATA = {24'd0, rx_data};
                    rx_rd_en = !rx_empty;
                end

                32'h08: begin
                    PRDATA = {
                        27'd0,
                        tx_busy,
                        rx_empty,
                        rx_full,
                        tx_empty,
                        tx_full
                    };
                end

                32'h0C: begin
                    PRDATA = {30'd0, rx_enable, tx_enable};
                end

                32'h10: begin
                    PRDATA = {16'd0, baud_div};
                end

                32'h14: begin
                    PRDATA = {30'd0, rx_overflow, framing_error};
                end

                default: PRDATA = 0;
            endcase
        end
    end

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            tx_wr_en <= 0;
            tx_wr_data <= 0;
            tx_enable <= 1;
            rx_enable <= 1;
            baud_div <= 16'd16;
            PSLVERR <= 0;
        end else begin
            tx_wr_en <= 0;
            PSLVERR <= 0;

            if (write_access) begin
                case (PADDR)
                    32'h00: begin
                        if (!tx_full) begin
                            tx_wr_en <= 1;
                            tx_wr_data <= PWDATA[7:0];
                        end else begin
                            PSLVERR <= 1;
                        end
                    end

                    32'h0C: begin
                        tx_enable <= PWDATA[0];
                        rx_enable <= PWDATA[1];
                    end

                    32'h10: begin
                        baud_div <= PWDATA[15:0];
                    end

                    default: PSLVERR <= 1;
                endcase
            end
        end
    end

endmodule
