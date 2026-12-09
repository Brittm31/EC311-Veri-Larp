`timescale 1ns / 1ps
//
//
module text_renderer #(
    parameter COLS   = 40,
    parameter ROWS   = 30,
    parameter AW     = 11,
    parameter H_PIX  = 320,
    parameter V_PIX  = 240
)(
    input             clk,

    input      [8:0]  x,
    input      [8:0]  y,

    output     [AW-1:0] char_addr,       
    input      [7:0]    char_code,       

    
    output reg        text_pix,        
    output reg [8:0]  x_dly,             
    output reg [8:0]  y_dly,
    output reg        in_range          
    );

    
    wire [5:0] char_col = x[8:3];        
    wire [4:0] char_row = y[7:3];       
    wire       on_screen = (x < H_PIX) && (y < V_PIX);

    assign char_addr = {{(AW-11){1'b0}},
                        ({6'b0, char_row} << 5) + ({6'b0, char_row} << 3)}
                       + {{(AW-6){1'b0}}, char_col};

    reg [2:0] yf_1;
    reg [2:0] xf_1;
    reg [8:0] x_1, y_1;
    reg       ok_1;

    always @(posedge clk) begin
        yf_1 <= y[2:0];
        xf_1 <= x[2:0];
        x_1  <= x;
        y_1  <= y;
        ok_1 <= on_screen;
    end
    
    wire [7:0] font_row;
    font_rom u_font (
        .clk       (clk),
        .char_code (char_code[6:0]),    
        .row       (yf_1),
        .row_bits  (font_row));

    reg [2:0] xf_2;
    reg       ok_2;

    always @(posedge clk) begin
        xf_2     <= xf_1;
        ok_2     <= ok_1;
        x_dly    <= x_1;
        y_dly    <= y_1;
        in_range <= ok_1;
    end

    always @(*)
        text_pix = ok_2 & font_row[3'd7 - xf_2];

endmodule
