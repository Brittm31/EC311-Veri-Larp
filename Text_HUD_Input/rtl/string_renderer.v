`timescale 1ns / 1ps
//
//
module string_renderer #(
    parameter MAXLEN = 32,                          
    parameter LEN    = 11,                          
    parameter [8*32-1:0] TEXT = "HELLO WORLD",     
    parameter COL0   = 0,                           
    parameter ROW0   = 0                            
)(
    input            clk,
    input      [8:0] x,            
    input      [8:0] y,
    output reg       pix,            
    output reg       hit            
    );

   
    wire [5:0] col = x[8:3];
    wire [4:0] row = y[7:3];

    wire on_row  = (row == ROW0);
    wire on_cols = (col >= COL0) && (col < (COL0 + LEN));
    wire in_str  = on_row && on_cols;

    
    wire [5:0] idx = in_str ? (col - COL0) : 6'd0;

    reg [7:0] ch;
    always @(*)
        ch = TEXT[(LEN-1-idx)*8 +: 8];

   
    reg [7:0] ch_1;
    reg [2:0] yf_1, xf_1;
    reg       in_str_1;

    always @(posedge clk) begin
        ch_1     <= in_str ? ch : 8'h20;
        yf_1     <= y[2:0];
        xf_1     <= x[2:0];
        in_str_1 <= in_str;
    end

    wire [7:0] font_row;
    font_rom u_font (
        .clk       (clk),
        .char_code (ch_1[6:0]),
        .row       (yf_1),
        .row_bits  (font_row));

    reg [2:0] xf_2;
    always @(posedge clk) begin
        xf_2 <= xf_1;
        hit  <= in_str_1;
    end

    always @(*)
        pix = hit & font_row[3'd7 - xf_2];

endmodule
