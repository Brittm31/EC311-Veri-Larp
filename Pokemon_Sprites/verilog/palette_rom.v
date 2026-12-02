
`timescale 1ns / 1ps

module palette_rom(
    input [2:0] sprite_id,
    input [3:0] pixel,
    output reg [11:0] color
);

    reg [11:0] gengar    [0:15];
    reg [11:0] lickitung [0:15];
    reg [11:0] snorlax   [0:15];
    reg [11:0] pikachu   [0:15];
    reg [11:0] wobbuffet [0:15];
    reg [11:0] caterpie  [0:15];

    initial begin
        $readmemh("palette_0_gengar.mem", gengar);
        $readmemh("palette_1_lickitung.mem", lickitung);
        $readmemh("palette_2_snorlax.mem", snorlax);
        $readmemh("palette_3_pikachu.mem", pikachu);
        $readmemh("palette_4_wobbuffet.mem", wobbuffet);
        $readmemh("palette_5_caterpie.mem", caterpie);
    end

    always @(*) begin
        case (sprite_id)

            3'd0: color = gengar[pixel];
            3'd1: color = lickitung[pixel];
            3'd2: color = snorlax[pixel];
            3'd3: color = pikachu[pixel];
            3'd4: color = wobbuffet[pixel];
            3'd5: color = caterpie[pixel];

            default: color = 12'h000;

        endcase
    end

endmodule
