`timescale 1ns / 1ps


//also from lab 2
module display_driver(
    input clk,
    input [31:0] digits,
    output [6:0] seg,
    output reg [7:0] an
    );

    reg [19:0] count = 0;
    always @(posedge clk) count <= count + 1;

    reg [3:0] hex;
    always @(*) begin
        case (count[19:17])
            3'b000: begin an = 8'b11111110; hex = digits[3:0];   end  
            3'b001: begin an = 8'b11111101; hex = digits[7:4];   end  
            3'b010: begin an = 8'b11111011; hex = digits[11:8];  end  
            3'b011: begin an = 8'b11110111; hex = digits[15:12]; end  
            3'b100: begin an = 8'b11101111; hex = digits[19:16]; end
            3'b101: begin an = 8'b11011111; hex = digits[23:20]; end
            3'b110: begin an = 8'b10111111; hex = digits[27:24]; end
            3'b111: begin an = 8'b01111111; hex = digits[31:28]; end
        endcase
    end

    hex_7seg seg_decode(.hex(hex), .seg(seg));
endmodule
