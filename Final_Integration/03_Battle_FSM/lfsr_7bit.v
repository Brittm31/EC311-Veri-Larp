
`timescale 1ns / 1ps

module lfsr_8bit(
    input clk,
    output [6:0] rand_0_127,
    output reg [6:0] lfsr
);

    wire feedback;

    assign feedback = lfsr[6] ^ lfsr[3];

    initial lfsr = 7'h7F;

    always @(posedge clk)
        lfsr <= {lfsr[5:0], feedback};

    assign rand_0_127 = lfsr;

endmodule
