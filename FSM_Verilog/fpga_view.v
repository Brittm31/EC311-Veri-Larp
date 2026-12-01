`timescale 1ns / 1ps

module fpga_view(
    input CLK100MHZ,
    input [3:0] SW,         // SW[3:0] move selection
    input BTNC,             // confirmation
    input BTNU,             // reset
    output [15:0] LED,
    output CA, CB, CC, CD, CE, CF, CG, DP,
    output [7:0] AN
);
    // one-clock pulse per button press
    wire debounced_button;
    debouncer db(.clk(CLK100MHZ), .rst(BTNU), .button(BTNC),
                 .debounced_button(debounced_button));

    wire [2:0] p_id, e_id, p_fainted, e_fainted;
    wire [3:0] state;
    wire [1:0] moves_done, result;
    wire player_turn;
    wire [31:0] digits;
    wire [6:0] seg;
    wire [7:0] an;
    wire [7:0] max_p_hp, max_e_hp, p_hp, e_hp;
    main_fsm game(.clk(CLK100MHZ), .reset(BTNU), .confirm(debounced_button), .selection(SW),
                .state(state), .moves_done(moves_done), .player_move(player_turn), .result(result), 
                .p_hp(p_hp), .e_hp(e_hp), .p_hp_max(max_p_hp), .e_hp_max(max_e_hp), .p_id(p_id), .e_id(e_id), 
                .p_faint_count(p_fainted), .e_faint_count(e_fainted), .msg_id(), .arg_a(), .arg_b(), .game_state());
    wire [2:0] current_id = player_turn ? p_id : e_id;
    wire [7:0] current_max_hp = player_turn ? max_e_hp : max_p_hp;
    wire [7:0] current_hp = player_turn ? e_hp : p_hp;
    
     
    //leds works going towards the center 
    //left shows enemy faint counts one by one towards the center 
    wire [2:0] l_leds = {e_fainted >= 3'd1, e_fainted >= 3'd2, e_fainted >= 3'd3};   // 100, 110, 111
    wire [2:0] r_leds = {p_fainted >= 3'd3, p_fainted >= 3'd2, p_fainted >= 3'd1};   // 001, 011, 111
    assign LED = {l_leds, 4'b0000, player_turn, 5'b00000, r_leds};
    
//        TITLE = 4'd0,
//        SEND_ENEMY = 4'd1,
//        SEND_PLAYER  = 4'd2,
//        MOVE_SELECTION = 4'd3,
//        DETERMINE_ORDER = 4'd4,
//        MOVE_USED = 4'd5,
//        EXECUTE_MOVE = 4'd6,
//        FAINT_CHECK = 4'd7,
//        FAINTED = 4'd8,
//        SEND_NEXT = 4'd9,
//        WIN = 4'd10,
//        LOSE = 4'd11,
//        MOVE_RESULT = 4'd12;
//        HIT, MISSED, POWER UP, MAXED
    //current pokemon, max hp (2), current hp (2), moves done, move result, state
    assign digits = {1'b0, current_id, current_max_hp, current_hp, 2'b00, moves_done, 2'b00, result, state};

    display_driver disp(.clk(CLK100MHZ), .digits(digits), .seg(seg), .an(an));

    assign {CG, CF, CE, CD, CC, CB, CA} = seg;
    assign AN = {an};      // all 8 are on
    assign DP = 1'b1;
endmodule
