`timescale 1ns / 1ps
//
//
module cursor_from_switches(
    input      [3:0] selection,     // main_fsm's selection input (SW[3:0])
    input      [1:0] hold_cursor,   
    output reg [1:0] menu_cursor,   
    output           armed          
    );

    assign armed = |selection;

    always @(*) begin
        if      (selection[0]) menu_cursor = 2'd0;   
        else if (selection[1]) menu_cursor = 2'd1;   
        else if (selection[2]) menu_cursor = 2'd2;  
        else if (selection[3]) menu_cursor = 2'd3;
        else                   menu_cursor = hold_cursor;
    end

endmodule
