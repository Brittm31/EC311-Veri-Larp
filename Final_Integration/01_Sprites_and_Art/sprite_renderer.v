
`timescale 1ns / 1ps

module sprite_renderer(
    input clk,

    input [8:0] x,
    input [7:0] y,

    input [8:0] sprite_x,
    input [7:0] sprite_y,

    input [2:0] sprite_id,
    input mirror,
    input enable,

    output [11:0] color,
    output valid
);

    wire inside_sprite;

    wire [5:0] local_x;
    wire [5:0] local_y;
    wire [5:0] read_x;

    wire [11:0] address;
    wire [3:0] pixel;

    reg inside_delayed;
    reg [2:0] id_delayed;

    // Check if current pixel is inside the sprite
    assign inside_sprite =
        enable &&
        (x >= sprite_x) &&
        ({1'b0, x} < {1'b0, sprite_x} + 10'd64) &&
        (y >= sprite_y) &&
        ({1'b0, y} < {1'b0, sprite_y} + 9'd64);

    // Convert screen coordinates to sprite coordinates
    assign local_x = x - sprite_x;
    assign local_y = y - sprite_y;

    // Mirror horizontally when needed
    assign read_x = mirror ? (6'd63 - local_x) : local_x;

    // Equivalent to local_y * 64 + read_x
    assign address = {local_y, read_x};

    // Read sprite memory
    sprite_rom rom(
        .clk(clk),
        .sprite_id(sprite_id),
        .address(address),
        .pixel(pixel)
    );

    // Match the one-clock ROM delay
    always @(posedge clk) begin

        inside_delayed <= inside_sprite;
        id_delayed <= sprite_id;

    end

    // Convert palette index to RGB color
    palette_rom palette(
        .sprite_id(id_delayed),
        .pixel(pixel),
        .color(color)
    );

    // Index 0 is transparent
    assign valid = inside_delayed && (pixel != 4'd0);

endmodule
