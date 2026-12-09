`timescale 1ns / 1ps
//
//
module hp_numbers #(
    parameter HP_W = 8                    // matches main_fsm's p_hp / e_hp
)(
    input      [HP_W-1:0] hp,
    input      [HP_W-1:0] hp_max,
    input      [2:0]      idx,            // character index, 0 = first
    output reg [7:0]      ch,             // ASCII
    output reg [3:0]      len             // total characters, 1 .. 7
    );

    wire [HP_W-1:0] hp_c = (hp > hp_max) ? hp_max : hp;

    wire [11:0] cur_bcd, max_bcd;
    binary_to_decimal #(.IN_W(HP_W), .DIGITS(3))
        u_cur (.bin(hp_c),   .bcd(cur_bcd));
    binary_to_decimal #(.IN_W(HP_W), .DIGITS(3))
        u_max (.bin(hp_max), .bcd(max_bcd));

    wire [1:0] cur_n = (cur_bcd[11:8] != 4'd0) ? 2'd3 :
                       (cur_bcd[7:4]  != 4'd0) ? 2'd2 : 2'd1;
    wire [1:0] max_n = (max_bcd[11:8] != 4'd0) ? 2'd3 :
                       (max_bcd[7:4]  != 4'd0) ? 2'd2 : 2'd1;

    always @(*)
        len = {2'b0, cur_n} + 4'd1 + {2'b0, max_n};       // digits + '/' + digits

    
    reg [2:0] pos;
    reg [3:0] nib;

    always @(*) begin
        pos = 3'd0;
        nib = 4'd0;
        if (idx < {1'b0, cur_n}) begin
            
            pos = idx;
            nib = cur_bcd[4*({1'b0, cur_n} - 3'd1 - pos) +: 4];
            ch  = 8'h30 + {4'b0, nib};                   // '0' + digit
        end else if (idx == {1'b0, cur_n}) begin
            ch  = 8'h2F;                                 // '/'
        end else if ({1'b0, idx} < len) begin
            pos = idx - {1'b0, cur_n} - 3'd1;
            nib = max_bcd[4*({1'b0, max_n} - 3'd1 - pos) +: 4];
            ch  = 8'h30 + {4'b0, nib};
        end else begin
            ch  = 8'h20;                                 // past the end: space
        end
    end

endmodule
