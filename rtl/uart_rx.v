
module uart_rx (
    input wire clk,
    input wire rst,
    input wire rx,
    input wire [15:0] baud_div,
    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg framing_error
);

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg rx_meta;
    reg rx_sync;

    reg [1:0] state;
    reg [15:0] count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            count <= 0;
            bit_index <= 0;
            shift_reg <= 0;
            rx_data <= 0;
            rx_valid <= 0;
            framing_error <= 0;
        end else begin
            rx_valid <= 0;
            framing_error <= 0;

            case (state)
                IDLE: begin
                    count <= 0;

                    if (!rx_sync && baud_div >= 2)
                        state <= START;
                end

                START: begin
                    if (count >= (baud_div >> 1)) begin
                        count <= 0;

                        if (!rx_sync) begin
                            bit_index <= 0;
                            state <= DATA;
                        end else begin
                            state <= IDLE;
                        end
                    end else begin
                        count <= count + 1'b1;
                    end
                end

                DATA: begin
                    if (count >= baud_div - 1'b1) begin
                        count <= 0;
                        shift_reg[bit_index] <= rx_sync;

                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;
                    end else begin
                        count <= count + 1'b1;
                    end
                end

                STOP: begin
                    if (count >= baud_div - 1'b1) begin
                        count <= 0;

                        if (rx_sync) begin
                            rx_data <= shift_reg;
                            rx_valid <= 1'b1;
                        end else begin
                            framing_error <= 1'b1;
                        end

                        state <= IDLE;
                    end else begin
                        count <= count + 1'b1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
