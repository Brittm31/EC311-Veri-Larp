`timescale 1ns / 1ps
//
//
module message_rom(
    input      [5:0] msg_id,
    input      [2:0] tok_idx,         // which token, 0 first
    output reg [1:0] kind,
    output reg       space_before,
    output reg [4:0] str_id
    );

    localparam [1:0] KIND_END  = 2'd0,
                     KIND_LIT  = 2'd1,
                     KIND_MON  = 2'd2,
                     KIND_MOVE = 2'd3;

    localparam MAX_TOKENS = 6;

    always @(*) begin
        kind         = KIND_END;
        space_before = 1'b0;
        str_id       = 5'd0;
        case (msg_id)
            6'd0 : begin case (tok_idx)   // MSG_NONE : (blank)
                default: kind = KIND_END;
            endcase end
            6'd1 : begin case (tok_idx)   // MSG_TITLE : Press SELECT to start
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd1 ; end  // "Press SELECT"
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd2 ; end  // "to start"
                default: kind = KIND_END;
            endcase end
            6'd2 : begin case (tok_idx)   // MSG_ENEMY_SENDS : Foe sends out {mon}!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd3 ; end  // "Foe sends"
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd4 ; end  // "out"
                3'd2: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd3: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd5 ; end  // "!"
                default: kind = KIND_END;
            endcase end
            6'd3 : begin case (tok_idx)   // MSG_PLAYER_SENDS : Go! {mon}!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd6 ; end  // "Go!"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd5 ; end  // "!"
                default: kind = KIND_END;
            endcase end
            6'd4 : begin case (tok_idx)   // MSG_MENU_PROMPT : What will {mon} do?
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd7 ; end  // "What will"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd8 ; end  // "do?"
                default: kind = KIND_END;
            endcase end
            6'd5 : begin case (tok_idx)   // MSG_PLAYER_USED : {mon} used {move}!
                3'd0: begin kind = KIND_MON ; space_before = 1'b0; str_id = 5'd0 ; end
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd9 ; end  // "used"
                3'd2: begin kind = KIND_MOVE; space_before = 1'b1; str_id = 5'd0 ; end
                3'd3: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd5 ; end  // "!"
                default: kind = KIND_END;
            endcase end
            6'd6 : begin case (tok_idx)   // MSG_ENEMY_USED : Foe {mon} used {move}!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd10; end  // "Foe"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd9 ; end  // "used"
                3'd3: begin kind = KIND_MOVE; space_before = 1'b1; str_id = 5'd0 ; end
                3'd4: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd5 ; end  // "!"
                default: kind = KIND_END;
            endcase end
            6'd7 : begin case (tok_idx)   // MSG_PLAYER_MISSED : {mon}'s attack missed!
                3'd0: begin kind = KIND_MON ; space_before = 1'b0; str_id = 5'd0 ; end
                3'd1: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd11; end  // "'s attack"
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd12; end  // "missed!"
                default: kind = KIND_END;
            endcase end
            6'd8 : begin case (tok_idx)   // MSG_ENEMY_MISSED : Foe {mon}'s attack missed!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd10; end  // "Foe"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd11; end  // "'s attack"
                3'd3: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd12; end  // "missed!"
                default: kind = KIND_END;
            endcase end
            6'd9 : begin case (tok_idx)   // MSG_PLAYER_ATK_UP : {mon}'s Attack rose!
                3'd0: begin kind = KIND_MON ; space_before = 1'b0; str_id = 5'd0 ; end
                3'd1: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd13; end  // "'s Attack"
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd14; end  // "rose!"
                default: kind = KIND_END;
            endcase end
            6'd10: begin case (tok_idx)   // MSG_ENEMY_ATK_UP : Foe {mon}'s Attack rose!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd10; end  // "Foe"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd13; end  // "'s Attack"
                3'd3: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd14; end  // "rose!"
                default: kind = KIND_END;
            endcase end
            6'd11: begin case (tok_idx)   // MSG_PLAYER_ATK_MAX : {mon}'s Attack is maxed!
                3'd0: begin kind = KIND_MON ; space_before = 1'b0; str_id = 5'd0 ; end
                3'd1: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd15; end  // "'s Attack is"
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd16; end  // "maxed!"
                default: kind = KIND_END;
            endcase end
            6'd12: begin case (tok_idx)   // MSG_ENEMY_ATK_MAX : Foe {mon}'s Attack is maxed!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd10; end  // "Foe"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd15; end  // "'s Attack is"
                3'd3: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd16; end  // "maxed!"
                default: kind = KIND_END;
            endcase end
            6'd13: begin case (tok_idx)   // MSG_PLAYER_FAINTED : {mon} fainted!
                3'd0: begin kind = KIND_MON ; space_before = 1'b0; str_id = 5'd0 ; end
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd17; end  // "fainted!"
                default: kind = KIND_END;
            endcase end
            6'd14: begin case (tok_idx)   // MSG_ENEMY_FAINTED : Foe {mon} fainted!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd10; end  // "Foe"
                3'd1: begin kind = KIND_MON ; space_before = 1'b1; str_id = 5'd0 ; end
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd17; end  // "fainted!"
                default: kind = KIND_END;
            endcase end
            6'd15: begin case (tok_idx)   // MSG_WIN : You won the battle!
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd18; end  // "You won the"
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd19; end  // "battle!"
                default: kind = KIND_END;
            endcase end
            6'd16: begin case (tok_idx)   // MSG_LOSE : You lost the battle...
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd20; end  // "You lost the"
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd21; end  // "battle..."
                default: kind = KIND_END;
            endcase end
            6'd17: begin case (tok_idx)   // MSG_RESTART : Press SELECT to play again
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd1 ; end  // "Press SELECT"
                3'd1: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd22; end  // "to play"
                3'd2: begin kind = KIND_LIT ; space_before = 1'b1; str_id = 5'd23; end  // "again"
                default: kind = KIND_END;
            endcase end
            default: begin case (tok_idx)   // unknown msg_id -> safe fallback
                3'd0: begin kind = KIND_LIT ; space_before = 1'b0; str_id = 5'd24; end  // "..."
                default: kind = KIND_END;
            endcase end
        endcase
    end

endmodule
