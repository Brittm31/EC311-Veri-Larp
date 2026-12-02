
`timescale 1ns / 1ps

module tb_sprite_renderer;

    reg clk = 0;

    reg [8:0] x = 0;
    reg [7:0] y = 0;

    reg [8:0] sprite_x = 32;
    reg [7:0] sprite_y = 92;

    reg [2:0] sprite_id = 0;

    reg mirror = 0;
    reg enable = 1;

    wire [11:0] color;
    wire valid;

    integer errors = 0;

    sprite_renderer uut(
        .clk(clk),
        .x(x),
        .y(y),
        .sprite_x(sprite_x),
        .sprite_y(sprite_y),
        .sprite_id(sprite_id),
        .mirror(mirror),
        .enable(enable),
        .color(color),
        .valid(valid)
    );

    always #5 clk = ~clk;

    task check_pixel;

        input [8:0] test_x;
        input [7:0] test_y;
        input [11:0] expected_address;
        input expected_inside;

        begin

            @(negedge clk);

            x = test_x;
            y = test_y;

            @(posedge clk);
            #1;

            if (uut.address !== expected_address ||
                uut.inside_delayed !== expected_inside) begin

                errors = errors + 1;
                $display("FAIL: x=%d y=%d", x, y);

            end

            else
                $display("PASS: x=%d y=%d", x, y);

        end

    endtask

    initial begin

        // Top-left pixel
        check_pixel(32, 92, 0, 1);

        // Next horizontal pixel
        check_pixel(33, 92, 1, 1);

        // Next row
        check_pixel(32, 93, 64, 1);

        // Bottom-right pixel
        check_pixel(95, 155, 4095, 1);

        // Mirrored sprite
        mirror = 1;

        check_pixel(32, 92, 63, 1);
        check_pixel(95, 92, 0, 1);

        // Outside sprite
        @(negedge clk);

        x = 96;
        y = 92;

        @(posedge clk);
        #1;

        if (valid !== 0)
            errors = errors + 1;

        // Disabled sprite
        @(negedge clk);

        enable = 0;
        x = 32;
        y = 92;

        @(posedge clk);
        #1;

        if (valid !== 0)
            errors = errors + 1;

        $display("Total errors: %d", errors);

        $finish;

    end

endmodule
