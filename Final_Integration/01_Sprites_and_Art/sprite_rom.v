
`timescale 1ns / 1ps

module sprite_rom(
    input clk,
    input [2:0] sprite_id,
    input [11:0] address,
    output reg [3:0] pixel
);

    reg [3:0] gengar    [0:4095];
    reg [3:0] lickitung [0:4095];
    reg [3:0] snorlax   [0:4095];
    reg [3:0] pikachu   [0:4095];
    reg [3:0] wobbuffet [0:4095];
    reg [3:0] caterpie  [0:4095];

    initial begin

        $readmemh("sprite_0_gengar.mem", gengar);
        $readmemh("sprite_1_lickitung.mem", lickitung);
        $readmemh("sprite_2_snorlax.mem", snorlax);
        $readmemh("sprite_3_pikachu.mem", pikachu);
        $readmemh("sprite_4_wobbuffet.mem", wobbuffet);
        $readmemh("sprite_5_caterpie.mem", caterpie);

    end

    always @(posedge clk) begin

        case (sprite_id)

            3'd0: pixel <= gengar[address];
            3'd1: pixel <= lickitung[address];
            3'd2: pixel <= snorlax[address];
            3'd3: pixel <= pikachu[address];
            3'd4: pixel <= wobbuffet[address];
            3'd5: pixel <= caterpie[address];

            default: pixel <= 4'd0;

        endcase

    end

endmodule
