`timescale 1ns / 1ps

module binary_to_decimal #(
    parameter IN_W   = 8,
    parameter DIGITS = 3
)(
    input  [IN_W-1:0]        bin,
    output reg [4*DIGITS-1:0] bcd      
    );

    integer i, j;
    reg [4*DIGITS-1:0] shifted;

    always @(*) begin
        shifted = {(4*DIGITS){1'b0}};
        for (i = IN_W - 1; i >= 0; i = i - 1) begin
            
            for (j = 0; j < DIGITS; j = j + 1)
                if (shifted[4*j +: 4] >= 4'd5)
                    shifted[4*j +: 4] = shifted[4*j +: 4] + 4'd3;
            
            shifted = shifted << 1;
            shifted[0] = bin[i];
        end
        bcd = shifted;
    end

endmodule
