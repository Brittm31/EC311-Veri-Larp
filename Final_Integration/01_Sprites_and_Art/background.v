
`timescale 1ns / 1ps

module background(
    input clk,
    input [8:0] x,
    input [7:0] y,

    output reg [11:0] color,
    output valid
);

    always @(posedge clk) begin

        // Enemy platform
        if (
            ((x >= 190 && x < 290) &&
             (y >= 87 && y < 102)) ||

            ((x >= 200 && x < 280) &&
             (y >= 82 && y < 102))
        ) begin

            if (x >= 200 && x < 280 &&
                y >= 87 && y < 97)
                color <= 12'hAC8;
            else
                color <= 12'h8A6;

        end

        // Player platform
        else if (
            ((x >= 14 && x < 114) &&
             (y >= 155 && y < 170)) ||

            ((x >= 24 && x < 104) &&
             (y >= 150 && y < 170))
        ) begin

            if (x >= 24 && x < 104 &&
                y >= 155 && y < 165)
                color <= 12'hAC8;
            else
                color <= 12'h8A6;

        end

        // Sky
        else if (y < 70)
            color <= 12'hDFD;

        // Horizon
        else if (y < 105)
            color <= 12'hCEC;

        // Grass
        else
            color <= 12'hBD9;

    end

    assign valid = 1'b1;

endmodule
