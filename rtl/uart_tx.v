
module uart_tx (
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,
    input wire [15:0] baud_div,
    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

    reg [7:0] data_reg;
    reg [15:0] baud_count;
    reg [3:0] bit_count;
    reg [1:0] state;

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx         <= 1'b1;
            tx_busy    <= 1'b0;
            tx_done    <= 1'b0;
            data_reg   <= 8'd0;
            baud_count <= 16'd0;
            bit_count  <= 4'd0;
            state      <= IDLE;
        end else begin
            tx_done <= 1'b0;

            case (state)
                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin
                        data_reg   <= tx_data;
                        baud_count <= 16'd0;
                        bit_count  <= 4'd0;
                        tx_busy    <= 1'b1;
                        tx         <= 1'b0;
                        state      <= START;
                    end
                end

                START: begin
                    if (baud_count >= baud_div - 1'b1) begin
                        baud_count <= 16'd0;
                        tx         <= data_reg[0];
                        state      <= DATA;
                    end else begin
                        baud_count <= baud_count + 1'b1;
                    end
                end

                DATA: begin
                    if (baud_count >= baud_div - 1'b1) begin
                        baud_count <= 16'd0;

                        if (bit_count == 4'd7) begin
                            tx    <= 1'b1;
                            state <= STOP;
                        end else begin
                            bit_count <= bit_count + 1'b1;
                            tx <= data_reg[bit_count + 1'b1];
                        end
                    end else begin
                        baud_count <= baud_count + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_count >= baud_div - 1'b1) begin
                        baud_count <= 16'd0;
                        tx_done    <= 1'b1;
                        tx_busy    <= 1'b0;
                        state      <= IDLE;
                    end else begin
                        baud_count <= baud_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                end
            endcase
        end
    end

endmodule
