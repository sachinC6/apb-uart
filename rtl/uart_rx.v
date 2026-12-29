module uart_rx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] baud_div,     // clock cycles per bit
    input  wire        rx,           // serial input, idles high
    output reg  [7:0]  rx_data,
    output reg         rx_valid,     // one-cycle pulse, good byte
    output reg         frame_error   // one-cycle pulse, bad stop bit
);
