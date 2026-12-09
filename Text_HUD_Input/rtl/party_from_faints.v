`timescale 1ns / 1ps
//
//
module party_from_faints #(
    parameter SLOTS     = 6,
    parameter TEAM_SIZE = 3           
)(
    input      [2:0]       faint_count,
    output reg [SLOTS-1:0] alive,
    output     [2:0]       active_slot
    );

    integer i;
    always @(*) begin
        alive = {SLOTS{1'b0}};
        for (i = 0; i < SLOTS; i = i + 1)
            alive[i] = (i < TEAM_SIZE) && (i >= faint_count);
    end

    assign active_slot = (faint_count < TEAM_SIZE) ? faint_count
                                                   : (TEAM_SIZE - 1);

endmodule
