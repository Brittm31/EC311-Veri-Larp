`timescale 1ns / 1ps
module tb_pokemon_game;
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
 integer i;
 initial begin
 rst=1; repeat(10) @(negedge clk); rst=0;
 repeat(10) @(negedge clk);
 press; press; press;
 if(dut.state !== 4'd3) begin $display("FAIL: menu not reached"); $finish; end
 down=1; repeat(20) @(negedge clk); down=0; repeat(20) @(negedge clk);
 if(dut.menu_cursor !== 2'd1) begin $display("FAIL: cursor"); $finish; end
 $display("PASS: menu and cursor");
 for(i=0;i<500 && dut.state!=10 && dut.state!=11;i=i+1) begin
 press;
 $display("state=%d player HP=%d enemy HP=%d message=%d",dut.state,dut.p_hp,dut.e_hp,dut.msg_id);
 end
 if(dut.state==10 || dut.state==11) $display("PASS: battle ended, state=%d",dut.state);
 else $display("FAIL: battle did not end within 500 presses");
 $finish;
 end
 initial begin #1000000; $display("FAIL: timeout"); $finish; end
endmodule
