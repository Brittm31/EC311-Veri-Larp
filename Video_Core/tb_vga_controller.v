`timescale 1ns / 1ps

module tb_vga_controller;

    reg clk = 0;
    reg rst = 1;

    wire pix_en;
    wire [9:0] px, py;
    wire [8:0] lx, ly;
    wire hsync, vsync;
    wire video_on, frame_start;

    integer cycle;
    integer expected_x;
    integer expected_y;

    vga_controller dut(
        .clk(clk),
        .rst(rst),
        .pix_en(pix_en),
        .px(px),
        .py(py),
        .lx(lx),
        .ly(ly),
        .hsync(hsync),
        .vsync(vsync),
        .video_on(video_on),
        .frame_start(frame_start)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;

        for (cycle = 1; cycle <= 1680000;
             cycle = cycle + 1) begin

            @(posedge clk);
            #1;

            expected_x = (cycle / 4) % 800;
            expected_y = ((cycle / 4) / 800) % 525;

            if (px !== expected_x || py !== expected_y)
                $fatal(1, "Pixel counter failed");

            if (pix_en !== (cycle % 4 == 3))
                $fatal(1, "Pixel enable failed");

            if (lx !== (expected_x / 2) ||
                ly !== (expected_y / 2))
                $fatal(1, "Logical coordinates failed");

            if (hsync !== !(px >= 656 && px < 752))
                $fatal(1, "Horizontal sync failed");

            if (vsync !== !(py >= 490 && py < 492))
                $fatal(1, "Vertical sync failed");

            if (video_on !== (px < 640 && py < 480))
                $fatal(1, "Video enable failed");

            if (frame_start !==
                (pix_en && px == 0 && py == 480))
                $fatal(1, "Frame start failed");
        end

        $display("All VGA controller tests passed");
        $finish;
    end

endmodule
