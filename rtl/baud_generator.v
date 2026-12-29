
module baud_generator (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire [15:0] baud_div,
    output reg baud_tick
);

    reg [15:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 0;
            baud_tick <= 0;
        end else begin
            baud_tick <= 0;

            if (!enable || baud_div == 0) begin
                count <= 0;
            end else if (count >= baud_div - 1'b1) begin
                count <= 0;
                baud_tick <= 1;
            end else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule
