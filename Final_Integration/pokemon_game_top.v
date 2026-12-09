`timescale 1ns / 1ps

module pokemon_game_top #(parameter DEBOUNCE_CYCLES = 1000000) (
    input         CLK100MHZ,
    input  [15:0] SW,
    input         BTNU,
    input         BTND,
    input         BTNC,
    input         BTNL,
    input         BTNR,
    output [15:0] LED,
    output [3:0]  VGA_R,
    output [3:0]  VGA_G,
    output [3:0]  VGA_B,
    output        VGA_HS,
    output        VGA_VS,
    output CA, CB, CC, CD, CE, CF, CG, DP,
    output [7:0] AN
);

    wire clk = CLK100MHZ;
    wire rst = BTNR;

    // BUTTON INPUTS
    wire btn_up, btn_down, btn_select, btn_back;

    button_input #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES),
        .CNT_W(20)
    ) u_btns (
        .clk(clk),
        .rst(rst),
        .btn_up_raw(BTNU),
        .btn_down_raw(BTND),
        .btn_select_raw(BTNC),
        .btn_back_raw(BTNL),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .btn_select(btn_select),
        .btn_back(btn_back),
        .btn_up_level(),
        .btn_down_level(),
        .btn_select_level(),
        .btn_back_level()
    );

    // GAME SIGNALS
    wire [2:0] game_state, p_id, e_id, arg_a;
    wire [7:0] p_hp, e_hp, p_hp_max, e_hp_max;
    wire [5:0] msg_id, alive_player, alive_enemy;
    wire [4:0] arg_b;

    wire [2:0] p_faint_count, e_faint_count;
    wire [2:0] active_player, active_enemy;
    wire [2:0] team_size = 3'd3;

    wire [3:0] state, selection;
    wire [1:0] menu_cursor, result;

    // NEW: FPGA debugging signals
    wire [1:0] moves_done;
    wire player_turn;

    wire menu_mode = (game_state == 3'd1);
    wire menu_confirm;

    // MENU NAVIGATION
    menu_nav u_nav (
        .clk(clk),
        .rst(rst),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .btn_select(btn_select),
        .btn_back(btn_back),
        .menu_active(menu_mode),
        .menu_cursor(menu_cursor),
        .selection(selection),
        .select_pulse(menu_confirm),
        .back_pulse()
    );

    // AUTOMATIC CALCULATION STATES
    wire auto_step = (
        state == 4'd4 ||
        state == 4'd6 ||
        state == 4'd7 ||
        state == 4'd9 ||
        (state == 4'd12 && result == 2'd0)
    );

    wire confirm = auto_step |
                   (menu_mode ? menu_confirm : btn_select);

    // MAIN BATTLE FSM
    main_fsm game (
        .clk(clk),
        .reset(rst),
        .confirm(confirm),
        .selection(selection),
        .state(state),
        .moves_done(moves_done),
        .player_move(player_turn),
        .result(result),
        .p_hp(p_hp),
        .e_hp(e_hp),
        .p_hp_max(p_hp_max),
        .e_hp_max(e_hp_max),
        .p_id(p_id),
        .e_id(e_id),
        .p_faint_count(p_faint_count),
        .e_faint_count(e_faint_count),
        .msg_id(msg_id),
        .arg_a(arg_a),
        .arg_b(arg_b),
        .game_state(game_state)
    );

    // PARTY INDICATORS
    party_from_faints #(.TEAM_SIZE(3)) u_pp (
        .faint_count(p_faint_count),
        .alive(alive_player),
        .active_slot(active_player)
    );

    party_from_faints #(.TEAM_SIZE(3)) u_pe (
        .faint_count(e_faint_count),
        .alive(alive_enemy),
        .active_slot(active_enemy)
    );

    // VGA TIMING
    wire pix_en, frame_start, hsync, vsync, video_on;
    wire [8:0] lx, ly;

    vga_sync_640x480 u_vga (
        .clk(clk),
        .rst(rst),
        .pix_en(pix_en),
        .px(),
        .py(),
        .lx(lx),
        .ly(ly),
        .frame_start(frame_start),
        .hsync(hsync),
        .vsync(vsync),
        .video_on(video_on)
    );

    // HUD
    wire [11:0] hud_rgb;
    wire hud_on, hud_busy;
    wire [8:0] hud_x, hud_y;

    hud_top u_hud (
        .clk(clk),
        .rst(rst),
        .frame_start(frame_start),
        .p_id(p_id),
        .e_id(e_id),
        .p_hp(p_hp),
        .p_hp_max(p_hp_max),
        .e_hp(e_hp),
        .e_hp_max(e_hp_max),
        .msg_id(msg_id),
        .arg_a(arg_a),
        .arg_b(arg_b),
        .game_state(game_state),
        .menu_cursor(menu_cursor),
        .alive_player(alive_player),
        .alive_enemy(alive_enemy),
        .active_player(active_player),
        .active_enemy(active_enemy),
        .team_size(team_size),
        .x(lx),
        .y(ly),
        .hud_rgb(hud_rgb),
        .hud_on(hud_on),
        .hud_x(hud_x),
        .hud_y(hud_y),
        .hud_busy(hud_busy)
    );

    // SPRITE AND BACKGROUND SIGNALS
    wire [11:0] player_color;
    wire [11:0] enemy_color;
    wire [11:0] background_color;

    wire player_valid;
    wire enemy_valid;
    wire background_valid;

    wire battle_visible;

    assign battle_visible = (
        game_state >= 3'd1 &&
        game_state <= 3'd4
    );

    // PLAYER POKEMON
    sprite_renderer player_sprite (
        .clk(clk),
        .x(lx),
        .y(ly[7:0]),
        .sprite_x(9'd48),
        .sprite_y(8'd88),
        .sprite_id(p_id),
        .mirror(1'b1),
        .enable(battle_visible &&
                (p_id < 3'd6) && p_hp != 0),
        .color(player_color),
        .valid(player_valid)
    );

    // ENEMY POKEMON
    sprite_renderer enemy_sprite (
        .clk(clk),
        .x(lx),
        .y(ly[7:0]),
        .sprite_x(9'd208),
        .sprite_y(8'd16),
        .sprite_id(e_id),
        .mirror(1'b0),
        .enable(battle_visible &&
                (e_id < 3'd6) && e_hp != 0),
        .color(enemy_color),
        .valid(enemy_valid)
    );

    // BATTLE BACKGROUND
    background battle_background (
        .clk(clk),
        .x(lx),
        .y(ly[7:0]),
        .color(background_color),
        .valid(background_valid)
    );

    // COMBINE GRAPHICS LAYERS
    wire [11:0] pixel;

    assign pixel = hud_on       ? hud_rgb :
                   player_valid ? player_color :
                   enemy_valid  ? enemy_color :
                                  background_color;

    // VGA OUTPUT REGISTERS
    reg [11:0] rgb_q;
    reg hs_q, vs_q;

    always @(posedge clk) begin
        if (rst) begin
            rgb_q <= 12'h000;
            hs_q  <= 1'b1;
            vs_q  <= 1'b1;
        end else if (pix_en) begin
            rgb_q <= video_on ? pixel : 12'h000;
            hs_q  <= hsync;
            vs_q  <= vsync;
        end
    end

    assign VGA_R  = rgb_q[11:8];
    assign VGA_G  = rgb_q[7:4];
    assign VGA_B  = rgb_q[3:0];
    assign VGA_HS = hs_q;
    assign VGA_VS = vs_q;

    // ==========================================
    // NEW: FPGA LED DEBUGGING
    // ==========================================

    wire [2:0] l_leds;
    wire [2:0] r_leds;

    // Enemy faint count, moving toward center
    assign l_leds = {
        e_faint_count >= 3'd1,
        e_faint_count >= 3'd2,
        e_faint_count >= 3'd3
    };

    // Player faint count, moving toward center
    assign r_leds = {
        p_faint_count >= 3'd3,
        p_faint_count >= 3'd2,
        p_faint_count >= 3'd1
    };

    assign LED = {
        l_leds,
        4'b0000,
        player_turn,
        5'b00000,
        r_leds
    };

    // ==========================================
    // NEW: SEVEN-SEGMENT DEBUGGING
    // ==========================================

    wire [2:0] current_id;
    wire [7:0] current_max_hp;
    wire [7:0] current_hp;

    wire [31:0] digits;
    wire [6:0] seg;
    wire [7:0] an;

    assign current_id =
        player_turn ? p_id : e_id;

    assign current_max_hp =
        player_turn ? e_hp_max : p_hp_max;

    assign current_hp =
        player_turn ? e_hp : p_hp;

    assign digits = {
        1'b0,
        current_id,
        current_max_hp,
        current_hp,
        2'b00,
        moves_done,
        2'b00,
        result,
        state
    };

    display_driver disp (
        .clk(clk),
        .digits(digits),
        .seg(seg),
        .an(an)
    );

    assign {CG, CF, CE, CD, CC, CB, CA} = seg;
    assign AN = an;
    assign DP = 1'b1;

endmodule