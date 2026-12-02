
`timescale 1ns / 1ps

module tb_battle_visual;

    reg clk = 0;

    reg [8:0] x = 0;
    reg [7:0] y = 0;

    // Select Pokemon
    reg [2:0] p_id = 0; // Gengar
    reg [2:0] e_id = 3; // Pikachu

    wire [11:0] player_color;
    wire [11:0] enemy_color;
    wire [11:0] background_color;

    wire player_valid;
    wire enemy_valid;
    wire background_valid;

    reg [11:0] final_color;

    integer file;
    integer row;
    integer col;
    integer errors = 0;

    always #5 clk = ~clk;

    // Player Pokemon
    sprite_renderer player_sprite(
        .clk(clk),
        .x(x),
        .y(y),
        .sprite_x(9'd32),
        .sprite_y(8'd92),
        .sprite_id(p_id),
        .mirror(1'b1),
        .enable(1'b1),
        .color(player_color),
        .valid(player_valid)
    );

    // Enemy Pokemon
    sprite_renderer enemy_sprite(
        .clk(clk),
        .x(x),
        .y(y),
        .sprite_x(9'd208),
        .sprite_y(8'd24),
        .sprite_id(e_id),
        .mirror(1'b0),
        .enable(1'b1),
        .color(enemy_color),
        .valid(enemy_valid)
    );

    // Battle background
    background battle_background(
        .clk(clk),
        .x(x),
        .y(y),
        .color(background_color),
        .valid(background_valid)
    );

    // Combine the graphics
    always @(*) begin

        if (player_valid)
            final_color = player_color;

        else if (enemy_valid)
            final_color = enemy_color;

        else
            final_color = background_color;

    end

    // Export the battle scene
    initial begin

        file = $fopen("battle_preview.ppm", "w");

        if (file == 0) begin
            $display("ERROR: Cannot create image");
            $finish;
        end

        $fdisplay(file, "P3");
        $fdisplay(file, "320 240");
        $fdisplay(file, "255");

        for (row = 0; row < 240; row = row + 1) begin

            for (col = 0; col < 320; col = col + 1) begin

                @(negedge clk);

                x = col;
                y = row;

                @(posedge clk);
                #1;

                if ((^final_color === 1'bx) ||
                    (player_valid === 1'bx) ||
                    (enemy_valid === 1'bx)) begin

                    errors = errors + 1;
                    $fdisplay(file, "255 0 255");

                end

                else begin

                    $fdisplay(file, "%0d %0d %0d",
                        final_color[11:8] * 17,
                        final_color[7:4] * 17,
                        final_color[3:0] * 17
                    );

                end

            end

        end

        $fclose(file);

        $display("Battle image generated!");
        $display("Unknown pixel errors: %0d", errors);

        $finish;

    end

endmodule

