module apb_slave (
 input wire PCLK, PRESETn, PSEL, PENABLE, PWRITE,
 input wire [31:0] PADDR, PWDATA,
 output wire PREADY, output wire PSLVERR, output reg [31:0] PRDATA,
 output reg tx_wr_en, output reg [7:0] tx_wr_data,
 input wire tx_full, tx_empty,
 output reg rx_rd_en, input wire [7:0] rx_data,
 input wire rx_full, rx_empty, tx_busy,
 output reg tx_enable, rx_enable, output reg [15:0] baud_div,
 input wire framing_error, rx_overflow,
 output reg [1:0] error_clear
);
 wire access = PSEL && PENABLE;
 wire write_access = access && PWRITE;
 wire read_access = access && !PWRITE;
 reg tx_overflow;
 assign PREADY = 1'b1;
 // PSLVERR must be valid during the access phase, so it is combinational
 wire valid_addr = PADDR==32'h00 || PADDR==32'h04 || PADDR==32'h08 ||
                   PADDR==32'h0C || PADDR==32'h10 || PADDR==32'h14;
 wire bad_write = PADDR==32'h04 || PADDR==32'h08 ||
                  (PADDR==32'h00 && tx_full) ||
                  (PADDR==32'h10 && PWDATA[15:0] < 16'd2);
 assign PSLVERR = access && (!valid_addr || (PWRITE && bad_write));
 always @(*) begin
  PRDATA=0; rx_rd_en=0;
  if (read_access) case (PADDR)
   32'h00: PRDATA=0;
   32'h04: begin PRDATA={24'd0,rx_data}; rx_rd_en=!rx_empty; end
   32'h08: PRDATA={27'd0,tx_busy,rx_empty,rx_full,tx_empty,tx_full};
   32'h0C: PRDATA={30'd0,rx_enable,tx_enable};
   32'h10: PRDATA={16'd0,baud_div};
   32'h14: PRDATA={29'd0,tx_overflow,rx_overflow,framing_error};
   default: PRDATA=0;
  endcase
 end
 always @(posedge PCLK or negedge PRESETn) begin
  if (!PRESETn) begin
   tx_wr_en<=0; tx_wr_data<=0; tx_enable<=1; rx_enable<=1;
   baud_div<=16'd16; error_clear<=0; tx_overflow<=0;
  end else begin
   tx_wr_en<=0; error_clear<=0;
   if (write_access) case (PADDR)
    32'h00: if (!tx_full) begin tx_wr_en<=1; tx_wr_data<=PWDATA[7:0]; end
           else tx_overflow<=1;
    32'h0C: begin tx_enable<=PWDATA[0]; rx_enable<=PWDATA[1]; end
    32'h10: if (PWDATA[15:0] >= 16'd2) baud_div<=PWDATA[15:0];
    32'h14: begin error_clear<=PWDATA[1:0]; if (PWDATA[2]) tx_overflow<=0; end
    default: ;
   endcase
  end
 end
endmodule
