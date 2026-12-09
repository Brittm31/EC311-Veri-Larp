`timescale 1ns / 1ps
//
//
module creature_name_rom(
    input      [2:0] id,      
    input      [3:0] idx,    
    output reg [7:0]  ch,      
    output reg [3:0] len    
    );

    localparam MAX_LEN = 9;

    always @(*) begin
        ch  = 8'h20;                 
        len = 4'd0;
        case (id)
            3'd0: begin len = 4'd6; case (idx)
                4'd0: ch = 8'h47;  // G
                4'd1: ch = 8'h65;  // e
                4'd2: ch = 8'h6E;  // n
                4'd3: ch = 8'h67;  // g
                4'd4: ch = 8'h61;  // a
                4'd5: ch = 8'h72;  // r
                default: ch = 8'h20;
            endcase end   
            3'd1: begin len = 4'd9; case (idx)
                4'd0: ch = 8'h4C;  // L
                4'd1: ch = 8'h69;  // i
                4'd2: ch = 8'h63;  // c
                4'd3: ch = 8'h6B;  // k
                4'd4: ch = 8'h69;  // i
                4'd5: ch = 8'h74;  // t
                4'd6: ch = 8'h75;  // u
                4'd7: ch = 8'h6E;  // n
                4'd8: ch = 8'h67;  // g
                default: ch = 8'h20;
            endcase end   
            3'd2: begin len = 4'd7; case (idx)
                4'd0: ch = 8'h53;  // S
                4'd1: ch = 8'h6E;  // n
                4'd2: ch = 8'h6F;  // o
                4'd3: ch = 8'h72;  // r
                4'd4: ch = 8'h6C;  // l
                4'd5: ch = 8'h61;  // a
                4'd6: ch = 8'h78;  // x
                default: ch = 8'h20;
            endcase end   // "Snorlax"
            3'd3: begin len = 4'd7; case (idx)
                4'd0: ch = 8'h50;  // P
                4'd1: ch = 8'h69;  // i
                4'd2: ch = 8'h6B;  // k
                4'd3: ch = 8'h61;  // a
                4'd4: ch = 8'h63;  // c
                4'd5: ch = 8'h68;  // h
                4'd6: ch = 8'h75;  // u
                default: ch = 8'h20;
            endcase end   
            3'd4: begin len = 4'd9; case (idx)
                4'd0: ch = 8'h57;  // W
                4'd1: ch = 8'h6F;  // o
                4'd2: ch = 8'h62;  // b
                4'd3: ch = 8'h62;  // b
                4'd4: ch = 8'h75;  // u
                4'd5: ch = 8'h66;  // f
                4'd6: ch = 8'h66;  // f
                4'd7: ch = 8'h65;  // e
                4'd8: ch = 8'h74;  // t
                default: ch = 8'h20;
            endcase end   
            3'd5: begin len = 4'd8; case (idx)
                4'd0: ch = 8'h43;  // C
                4'd1: ch = 8'h61;  // a
                4'd2: ch = 8'h74;  // t
                4'd3: ch = 8'h65;  // e
                4'd4: ch = 8'h72;  // r
                4'd5: ch = 8'h70;  // p
                4'd6: ch = 8'h69;  // i
                4'd7: ch = 8'h65;  // e
                default: ch = 8'h20;
            endcase end   
            default: begin ch = 8'h20; len = 4'd0; end
        endcase
    end

endmodule
