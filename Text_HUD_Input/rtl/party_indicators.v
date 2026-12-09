`timescale 1ns / 1ps
//
//
module party_indicators #(
    parameter SLOTS = 6
)(
    input      [SLOTS-1:0] alive,        
    input      [2:0]       active_slot,  
    input      [2:0]       team_size,    
    input      [2:0]       slot,        
    output reg [7:0]       ch           
    );

    localparam [7:0] GLYPH_ALIVE  = 8'h11,
                     GLYPH_ACTIVE = 8'h12,
                     GLYPH_FAINT  = 8'h13,
                     GLYPH_EMPTY  = 8'h14;

    reg slot_alive;

    always @(*) begin
        slot_alive = (slot < SLOTS) ? alive[slot[2:0]] : 1'b0;

        if (slot >= team_size)            ch = GLYPH_EMPTY;   
        else if (!slot_alive)             ch = GLYPH_FAINT;   
        else if (slot == active_slot)     ch = GLYPH_ACTIVE;  
        else                              ch = GLYPH_ALIVE;  
    end

endmodule
