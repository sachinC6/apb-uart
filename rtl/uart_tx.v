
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

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0] state;
    reg [7:0] data_reg;
    reg [15:0] count;
    reg [2:0] bit_index;

    wire baud_tick = (count >= baud_div - 1'b1);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
            data_reg  <= 8'd0;
            count     <= 16'd0;
            bit_index <= 3'd0;
        end else begin
            tx_done <= 1'b0;

            case (state)
                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;
                    count   <= 0;

                    if (tx_start && baud_div != 0) begin
                        data_reg  <= tx_data;
                        tx        <= 1'b0;
                        tx_busy   <= 1'b1;
                        bit_index <= 0;
                        count     <= 0;
                        state     <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        count <= 0;
                        tx <= data_reg[0];
                        state <= DATA;
                    end else begin
                        count <= count + 1'b1;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        count <= 0;

                        if (bit_index == 7) begin
                            tx <= 1'b1;
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                            tx <= data_reg[bit_index + 1'b1];
                        end
                    end else begin
                        count <= count + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        count <= 0;
                        tx_done <= 1'b1;
                        tx_busy <= 1'b0;
                        state <= IDLE;
                    end else begin
                        count <= count + 1'b1;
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
