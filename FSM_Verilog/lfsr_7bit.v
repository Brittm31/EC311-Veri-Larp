`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 03:48:56 PM
// Design Name: 
// Module Name: lfsr_8bit
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module lfsr_7bit(
    input clk,
    output [6:0] rand_0_127,
    output reg [6:0] lfsr
    );
    
    // feedback = XOR of taps 7 and 4 
    wire feedback = lfsr[6] ^ fsr[3];

    initial lfsr = 8'h7F;
    always @(posedge clk) 
        lfsr <= {lfsr[5:0], feedback}; // shift left, insert feedback
    
    //used in other modules
    assign rand_0_127 = lfsr[6:0];

endmodule
