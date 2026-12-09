`timescale 1ns / 1ps

module vga_controller(
    input clk,
    input rst,
    output pix_en,
    output [9:0] px,
    output [9:0] py,
    output [8:0] lx,
    output [8:0] ly,
    output hsync,
    output vsync,
    output video_on,
    output frame_start
);

    reg [9:0] h_count;
    reg [9:0] v_count;

    clock_controller u_clock(
        .clk(clk),
        .rst(rst),
        .pix_en(pix_en)
    );

    always @(posedge clk) begin
        if (rst) begin
            h_count <= 0;
            v_count <= 0;
        end
        else if (pix_en) begin
            if (h_count == 799) begin
                h_count <= 0;

                if (v_count == 524)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end
            else
                h_count <= h_count + 1;
        end
    end

    assign px = h_count;
    assign py = v_count;

    assign lx = h_count[9:1];
    assign ly = v_count[9:1];

    assign hsync = ~((h_count >= 656) &&
                     (h_count < 752));

    assign vsync = ~((v_count >= 490) &&
                     (v_count < 492));

    assign video_on = (h_count < 640) &&
                      (v_count < 480);

    assign frame_start = pix_en &&
                         (h_count == 0) &&
                         (v_count == 480);

endmodule

