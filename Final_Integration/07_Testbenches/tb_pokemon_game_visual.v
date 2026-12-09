`timescale 1ns / 1ps
module tb_pokemon_game_visual;
 reg clk=0, rst=0, up=0, down=0, select=0, back=0;
 wire [15:0] LED;
 wire [3:0] r,g,b;
 wire hs,vs;
 always #5 clk=~clk;
 pokemon_game_top #(.DEBOUNCE_CYCLES(4)) dut (
 .CLK100MHZ(clk), .SW(16'd0), .BTNU(up), .BTND(down),
 .BTNC(select), .BTNL(back), .BTNR(rst), .LED(LED),
 .VGA_R(r), .VGA_G(g), .VGA_B(b), .VGA_HS(hs), .VGA_VS(vs));
 task press;
 begin @(negedge clk); select=1; repeat(20) @(negedge clk);
 select=0; repeat(20) @(negedge clk); end
 endtask
 task capture;
 input [8*80-1:0] filename;
 integer f,x,y,n;
 begin
 // Wait for a HUD repaint, then the next visible frame.
 @(posedge clk); while (!dut.frame_start) @(posedge clk);
 @(posedge clk); while (!(dut.pix_en && dut.u_vga.hcnt==0 && dut.u_vga.vcnt==0)) @(posedge clk);
 f=$fopen(filename,"w");
 if(f==0) begin $display("FAIL: cannot open %s",filename); $finish; end
 $fdisplay(f,"P3\n640 480\n255");
 n=0;
 // Sample the registered VGA output after each pixel tick.
 while(n<307200) begin
 if(dut.pix_en && dut.video_on) begin
 #1;
 $fdisplay(f,"%0d %0d %0d",r*17,g*17,b*17);
 n=n+1;
 end
 if(n<307200) @(posedge clk);
 end
 $fclose(f);
 $display("CAPTURE: %0s state=%0d HP=%0d/%0d",filename,dut.state,dut.p_hp,dut.e_hp);
 end
 endtask
 integer i;
 reg attack_saved=0, faint_saved=0;
 initial begin
 rst=1; repeat(10) @(negedge clk); rst=0; repeat(10) @(negedge clk);
 capture("01_title.ppm");
 press; press; press;
 if(dut.state!==4'd3) begin $display("FAIL: menu not reached"); $finish; end
 capture("02_menu.ppm");
 @(negedge clk); down=1; repeat(20) @(negedge clk); down=0; repeat(20) @(negedge clk);
 capture("03_cursor.ppm");
 for(i=0;i<500 && dut.state!=10 && dut.state!=11;i=i+1) begin
 press;
 if(!attack_saved && dut.state==12) begin capture("04_attack.ppm"); attack_saved=1; end
 if(!faint_saved && dut.state==8) begin capture("05_fainted.ppm"); faint_saved=1; end
 end
 if(dut.state==10 || dut.state==11) begin capture("06_result.ppm"); $display("PASS: visual capture completed"); end
 else $display("FAIL: battle did not finish");
 $finish;
 end
 initial begin #300000000; $display("FAIL: visual timeout"); $finish; end
endmodule
