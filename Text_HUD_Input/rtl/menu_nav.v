`timescale 1ns / 1ps
//
//
module menu_nav(
    input            clk,
    input            rst,

    input            btn_up,        
    input            btn_down,
    input            btn_select,
    input            btn_back,

    input            menu_active,  
                                   

    output reg [1:0] menu_cursor,   
    output reg [3:0] selection,     
    output reg       select_pulse, 
    output reg       back_pulse    
    );

    always @(posedge clk) begin
        if (rst) begin
            menu_cursor  <= 2'd0;
            selection    <= 4'b0000;
            select_pulse <= 1'b0;
            back_pulse   <= 1'b0;
        end else begin
            select_pulse <= 1'b0;
            back_pulse   <= 1'b0;

            if (!menu_active) begin
                
                selection <= 4'b0000;
            end else begin
                if (btn_up)
                    menu_cursor <= menu_cursor - 2'd1;   
                else if (btn_down)
                    menu_cursor <= menu_cursor + 2'd1;  

                if (btn_select) begin
                    selection    <= 4'b0001 << menu_cursor;
                    select_pulse <= 1'b1;
                end else if (btn_back) begin
                    selection    <= 4'b0000;
                    back_pulse   <= 1'b1;
                end
            end
        end
    end

endmodule
