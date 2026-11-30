`timescale 1ns / 1ps

module fpga_view(
    input CLK100MHZ,
    input [3:0] SW,         // SW[3:0] move selection
    input BTNC,             // confirmation
    input BTNU,             // reset
    output [5:0] LED,       // faint counts
    output CA, CB, CC, CD, CE, CF, CG, DP,
    output [7:0] AN
);
    // one-clock pulse per button press
    wire debounced_button;
    debouncer db(.clk(CLK100MHZ), .rst(BTNU), .button(BTNC),
                 .debounced_button(debounced_button));

    wire [2:0] state, p_id, e_id;
    wire [1:0] moves_done, result;
    wire player_turn, g2, g3, unlocked, alarm, wrong;
    wire [15:0] digits;
    wire [6:0] seg;
    wire [3:0] an;

    main_fsm game(.clk(CLK100MHZ), .reset(BTNU), .confirm(debounced_button), .selection(SW),
                .state(state), .moves_done(moves_done), .player_move(player_turn), .result(result), 
                .p_hp(), .e_hp(), .p_hp_max(), .e_hp_max(), .p_id(p_id), .e_id(e_id), 
                .p_faint_count(), .e_faint_count)

    assign LED = {alarm, wrong, unlocked, g3, g2, g1};

    // leftmost digit = state code (0 to 6), rightmost digit = strike count
    assign digits = {1'b0, state, 4'h0, 4'h0, 2'b00, strikes};

    display_driver disp(.clk(CLK100MHZ), .digits(digits), .seg(seg), .an(an));

    assign {CG, CF, CE, CD, CC, CB, CA} = seg;
    assign AN = {4'b1111, an};      // 4 rightmost digits used, left 4 off
    assign DP = 1'b1;
endmodule
