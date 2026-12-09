`timescale 1ns / 1ps
// 
//
//
// 
//
module hud_composer #(
    // ---- character grid --------------------------------------------------
    parameter COLS        = 40,
    parameter ROWS        = 30,
    parameter AW          = 11,

    // Screen layout, from the rules spec section 7 ("Positions in 320 x 240
    // pixels"), converted from pixels at 8 pixels per character cell:
    //     enemy box  x 16,  y 16   -> col 2,  row 2
    //     player box x 168, y 112  -> col 21, row 14
    //     text box   x 8,   y 168, 304 wide, 64 tall -> col 1, row 21, 38 x 8
    parameter EP_C        = 2,    // enemy  info panel, top-left cell
    parameter EP_R        = 2,
    parameter PP_C        = 21,   // player info panel, top-left cell
    parameter PP_R        = 14,
    parameter PANEL_W     = 18,
    parameter PANEL_H     = 5,
    // Offsets inside an 18-cell-wide panel: cell 0 and 17 are the border, so
    // the usable content is cells 1..16.
    //   row+1 :  name (1..10)                party dots (11..16)
    //   row+2 :  "HP" (1..2)                 HP bar      (4..16, in pixels)
    //   row+3 :  HP numbers "244/244" (1..7)
    parameter NAME_DC     = 1,    // name   offset inside a panel
    parameter PARTY_DC    = 11,   // party dots offset inside a panel
    parameter HPN_DC      = 1,    // HP numbers offset inside a panel
    parameter MSG_C       = 1,
    parameter MSG_R       = 21,
    parameter MSG_H       = 8,
    parameter MSG_W       = 38,
    parameter MSG_TEXT_DC = 1,
    parameter MSG_TEXT_DR = 2,    // message sits on row 23
    
    parameter MSG_LINES   = 1,
    parameter MENU_R      = 25,   // first grid row (absolute, inside the box)
    parameter MENU_CUR_DC = 2,    // cursor arrow column, relative to MSG_C
    parameter MENU_NAME_DC= 4,    // move name column, relative to MSG_C
    parameter MENU_PITCH  = 18,   // cells from the left cell to the right
    
    parameter NAME_W      = 9,    // longest creature name ("Lickitung")
    parameter MOVE_W      = 12,   // longest move name ("Destiny Bond")
    parameter HPN_W       = 7,    // longest HP string ("255/255")
    parameter SLOTS       = 6,
    parameter HP_W        = 8
)(
    input                  clk,
    input                  rst,

   
    input                  frame_start,  // one clock at the start of vblank
    output                 busy,         // high while a repaint is in flight

    
    input  [2:0]           p_id,         // player creature id
    input  [2:0]           e_id,         // enemy  creature id
    input  [HP_W-1:0]      p_hp,
    input  [HP_W-1:0]      p_hp_max,
    input  [HP_W-1:0]      e_hp,
    input  [HP_W-1:0]      e_hp_max,
    input  [5:0]           msg_id,
    input  [2:0]           arg_a,        // creature referenced by the message
    input  [4:0]           arg_b,        // move     referenced by the message
    input                  menu_active,  // game_state == 1 (MENU)
    input                  show_panels,  // game_state != 0: the title screen
                                         // shows no HP panels (spec, game_state
                                         // table: TITLE = background + title
                                         // text only)
    input  [1:0]           menu_cursor,  // from menu_nav
    input  [SLOTS-1:0]     alive_player,
    input  [SLOTS-1:0]     alive_enemy,
    input  [2:0]           active_player,
    input  [2:0]           active_enemy,
    input  [2:0]           team_size,

   
    output reg             we,
    output reg [AW-1:0]    waddr,
    output reg [7:0]       wdata,

    .
    output reg [HP_W-1:0]  snap_p_hp,
    output reg [HP_W-1:0]  snap_p_hp_max,
    output reg [HP_W-1:0]  snap_e_hp,
    output reg [HP_W-1:0]  snap_e_hp_max,
    output reg             snap_menu_active,
    output reg             snap_show_panels
    );

    localparam [7:0] G_BLANK = 8'h20,
                     G_HLINE = 8'h18, G_VLINE = 8'h19,
                     G_TL    = 8'h1A, G_TR    = 8'h1B,
                     G_BL    = 8'h1C, G_BR    = 8'h1D,
                     G_ARROW = 8'h10;

    localparam [1:0] KIND_END  = 2'd0, KIND_LIT  = 2'd1,
                     KIND_MON  = 2'd2, KIND_MOVE = 2'd3;

    
    localparam [3:0] P_IDLE   = 4'd15,
                     P_BG     = 4'd0, P_ENAME  = 4'd1, P_PNAME  = 4'd2,
                     P_EHPN   = 4'd3, P_PHPN   = 4'd4, P_EPARTY = 4'd5,
                     P_PPARTY = 4'd6, P_MENU   = 4'd7, P_MSG    = 4'd8;

    localparam [1:0] M_EVAL = 2'd0, M_SPACE = 2'd1, M_CHAR = 2'd2;

    reg [3:0] phase;
    assign busy = (phase != P_IDLE);

    reg [2:0]       s_p_id, s_e_id;
    reg [5:0]       s_msg_id;
    reg [2:0]       s_arg_a;
    reg [4:0]       s_arg_b;
    reg [1:0]       s_menu_cursor;
    reg [SLOTS-1:0] s_alive_player, s_alive_enemy;
    reg [2:0]       s_active_player, s_active_enemy, s_team_size;

    reg [5:0] bg_c;          // background sweep column
    reg [4:0] bg_r;          // background sweep row
    reg [3:0] si;            // index within a field (name char, digit, slot)
    reg [1:0] mrow;          // which move row of the menu

    // message walk
    reg [1:0] mstate;
    reg [2:0] tok;
    reg [3:0] ci;
    reg [2:0] mline;
    reg [5:0] mcol;

    wire [7:0] e_name_ch, p_name_ch, mon_ch;
    wire [3:0] e_name_len, p_name_len, mon_len;
    creature_name_rom u_ename (.id(s_e_id),  .idx(si),  .ch(e_name_ch), .len(e_name_len));
    creature_name_rom u_pname (.id(s_p_id),  .idx(si),  .ch(p_name_ch), .len(p_name_len));
    creature_name_rom u_mon   (.id(s_arg_a), .idx(ci),  .ch(mon_ch),    .len(mon_len));

    // main_fsm's global move id is {creature_id, move_slot} 
    wire [4:0] menu_move_id = {s_p_id, mrow};
    // horizontal offset of this slot's grid cell: left column or right column
    wire [5:0] grid_dc = mrow[0] ? MENU_PITCH[5:0] : 6'd0;
    wire [7:0] menu_mv_ch, msg_mv_ch;
    wire [3:0] menu_mv_len, msg_mv_len;
    move_name_rom u_menu_mv (.id(menu_move_id), .idx(si - 4'd1),
                             .ch(menu_mv_ch), .len(menu_mv_len));
    move_name_rom u_msg_mv  (.id(s_arg_b),     .idx(ci),
                             .ch(msg_mv_ch),  .len(msg_mv_len));

    wire [7:0] e_hpn_ch, p_hpn_ch;
    wire [3:0] e_hpn_len, p_hpn_len;
    hp_numbers #(.HP_W(HP_W)) u_ehpn (
        .hp(snap_e_hp), .hp_max(snap_e_hp_max), .idx(si[2:0]),
        .ch(e_hpn_ch), .len(e_hpn_len));
    hp_numbers #(.HP_W(HP_W)) u_phpn (
        .hp(snap_p_hp), .hp_max(snap_p_hp_max), .idx(si[2:0]),
        .ch(p_hpn_ch), .len(p_hpn_len));

    wire [7:0] e_party_ch, p_party_ch;
    party_indicators #(.SLOTS(SLOTS)) u_eparty (
        .alive(s_alive_enemy),  .active_slot(s_active_enemy),
        .team_size(s_team_size), .slot(si[2:0]), .ch(e_party_ch));
    party_indicators #(.SLOTS(SLOTS)) u_pparty (
        .alive(s_alive_player), .active_slot(s_active_player),
        .team_size(s_team_size), .slot(si[2:0]), .ch(p_party_ch));

    wire [1:0] tkind;
    wire       tspace;
    wire [4:0] tstr;
    message_rom u_msg (.msg_id(s_msg_id), .tok_idx(tok),
                       .kind(tkind), .space_before(tspace), .str_id(tstr));

    wire [7:0] lit_ch;
    wire [3:0] lit_len;
    string_rom u_str (.id(tstr), .idx(ci), .ch(lit_ch), .len(lit_len));

    // the current token's length and its character at index ci
    reg  [4:0] tok_len;
    reg  [7:0] tok_ch;
    always @(*) begin
        case (tkind)
            KIND_LIT:  begin tok_len = {1'b0, lit_len};    tok_ch = lit_ch;    end
            KIND_MON:  begin tok_len = {1'b0, mon_len};    tok_ch = mon_ch;    end
            KIND_MOVE: begin tok_len = {1'b0, msg_mv_len}; tok_ch = msg_mv_ch; end
            default:   begin tok_len = 5'd0;               tok_ch = G_BLANK;   end
        endcase
    end

    // usable message text width -- 38, comfortably over the spec's 36
    wire [6:0] msg_tw = MSG_W - 2*MSG_TEXT_DC;
    // does this token still fit on the current line?
    wire [6:0] need   = {2'b0, tok_len} +
                        ((tspace && (mcol != 6'd0)) ? 7'd1 : 7'd0);
    wire       wrap   = (mcol != 6'd0) && (({1'b0, mcol} + need) > msg_tw);

    
    function [7:0] box_glyph;
        input [4:0] r;
        input [5:0] c;
        input integer br, bc, bh, bw;
        reg on_t, on_b, on_l, on_r;
        begin
            if (r >= br && r < br + bh && c >= bc && c < bc + bw) begin
                on_t = (r == br);
                on_b = (r == br + bh - 1);
                on_l = (c == bc);
                on_r = (c == bc + bw - 1);
                if      (on_t && on_l) box_glyph = G_TL;
                else if (on_t && on_r) box_glyph = G_TR;
                else if (on_b && on_l) box_glyph = G_BL;
                else if (on_b && on_r) box_glyph = G_BR;
                else if (on_t || on_b) box_glyph = G_HLINE;
                else if (on_l || on_r) box_glyph = G_VLINE;
                else                   box_glyph = G_BLANK;   // interior
            end else begin
                box_glyph = 8'h00;                            // not this box
            end
        end
    endfunction

    function [7:0] frame_char;
        input [4:0] r;
        input [5:0] c;
        input       menu;
        input       panels;
        reg [7:0] g;
        begin
            g = 8'h00;
            if (panels) begin
                g = box_glyph(r, c, EP_R, EP_C, PANEL_H, PANEL_W);
                if (g == 8'h00)
                    g = box_glyph(r, c, PP_R, PP_C, PANEL_H, PANEL_W);
            end
            if (g == 8'h00)
                g = box_glyph(r, c, MSG_R, MSG_C, MSG_H, MSG_W);
            if (g == 8'h00)
                g = G_BLANK;

            if (panels) begin
                if (r == EP_R + 2 && c == EP_C + 1) g = "H";
                if (r == EP_R + 2 && c == EP_C + 2) g = "P";
                if (r == PP_R + 2 && c == PP_C + 1) g = "H";
                if (r == PP_R + 2 && c == PP_C + 2) g = "P";
            end

            frame_char = g;
        end
    endfunction

    function [AW-1:0] cell_addr;
        input [4:0] r;
        input [5:0] c;
        begin
            cell_addr = ({{(AW-5){1'b0}}, r} << 5)
                      + ({{(AW-5){1'b0}}, r} << 3)
                      + {{(AW-6){1'b0}}, c};
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            phase  <= P_IDLE;
            bg_c   <= 6'd0;
            bg_r   <= 5'd0;
            si     <= 4'd0;
            mrow   <= 2'd0;
            mstate <= M_EVAL;
            tok    <= 3'd0;
            ci     <= 4'd0;
            mline  <= 3'd0;
            mcol   <= 6'd0;
            we     <= 1'b0;
            waddr  <= {AW{1'b0}};
            wdata  <= G_BLANK;
            snap_p_hp        <= {HP_W{1'b0}};
            snap_p_hp_max    <= {HP_W{1'b0}};
            snap_e_hp        <= {HP_W{1'b0}};
            snap_e_hp_max    <= {HP_W{1'b0}};
            snap_menu_active <= 1'b0;
            snap_show_panels <= 1'b0;
            s_p_id           <= 3'd0;
            s_e_id           <= 3'd0;
            s_msg_id         <= 6'd0;
            s_arg_a          <= 3'd0;
            s_arg_b          <= 5'd0;
            s_menu_cursor    <= 2'd0;
            s_alive_player   <= {SLOTS{1'b0}};
            s_alive_enemy    <= {SLOTS{1'b0}};
            s_active_player  <= 3'd0;
            s_active_enemy   <= 3'd0;
            s_team_size      <= 3'd0;
        end else begin
            we <= 1'b0;                       // default: no write this clock

            case (phase)

            P_IDLE: if (frame_start) begin
                snap_p_hp        <= p_hp;
                snap_p_hp_max    <= p_hp_max;
                snap_e_hp        <= e_hp;
                snap_e_hp_max    <= e_hp_max;
                snap_menu_active <= menu_active;
                snap_show_panels <= show_panels;
                s_p_id           <= p_id;
                s_e_id           <= e_id;
                s_msg_id         <= msg_id;
                s_arg_a          <= arg_a;
                s_arg_b          <= arg_b;
                s_menu_cursor    <= menu_cursor;
                s_alive_player   <= alive_player;
                s_alive_enemy    <= alive_enemy;
                s_active_player  <= active_player;
                s_active_enemy   <= active_enemy;
                s_team_size      <= team_size;
                phase            <= P_BG;
                bg_c             <= 6'd0;
                bg_r             <= 5'd0;
            end

            P_BG: begin
                we    <= 1'b1;
                waddr <= cell_addr(bg_r, bg_c);
                wdata <= frame_char(bg_r, bg_c, snap_menu_active, snap_show_panels);
                if (bg_c == COLS - 1) begin
                    bg_c <= 6'd0;
                    if (bg_r == ROWS - 1) begin
                        bg_r  <= 5'd0;
                        si    <= 4'd0;
                        mrow  <= 2'd0;
                        
                        if (snap_show_panels) begin
                            phase <= P_ENAME;
                        end else begin
                            phase  <= snap_menu_active ? P_MENU : P_MSG;
                            mstate <= M_EVAL;
                            tok    <= 3'd0;
                            ci     <= 4'd0;
                            mline  <= 3'd0;
                            mcol   <= 6'd0;
                        end
                    end else begin
                        bg_r <= bg_r + 5'd1;
                    end
                end else begin
                    bg_c <= bg_c + 6'd1;
                end
            end

            P_ENAME: begin
                we    <= 1'b1;
                waddr <= cell_addr(EP_R + 1, EP_C + NAME_DC + si);
                wdata <= (si < e_name_len) ? e_name_ch : G_BLANK;
                if (si == NAME_W - 1) begin si <= 4'd0; phase <= P_PNAME; end
                else                        si <= si + 4'd1;
            end

            P_PNAME: begin
                we    <= 1'b1;
                waddr <= cell_addr(PP_R + 1, PP_C + NAME_DC + si);
                wdata <= (si < p_name_len) ? p_name_ch : G_BLANK;
                if (si == NAME_W - 1) begin si <= 4'd0; phase <= P_EHPN; end
                else                        si <= si + 4'd1;
            end

            P_EHPN: begin
                we    <= 1'b1;
                waddr <= cell_addr(EP_R + 3, EP_C + HPN_DC + si);
                wdata <= (si < e_hpn_len) ? e_hpn_ch : G_BLANK;
                if (si == HPN_W - 1) begin si <= 4'd0; phase <= P_PHPN; end
                else                       si <= si + 4'd1;
            end

            P_PHPN: begin
                we    <= 1'b1;
                waddr <= cell_addr(PP_R + 3, PP_C + HPN_DC + si);
                wdata <= (si < p_hpn_len) ? p_hpn_ch : G_BLANK;
                if (si == HPN_W - 1) begin si <= 4'd0; phase <= P_EPARTY; end
                else                       si <= si + 4'd1;
            end

            P_EPARTY: begin
                we    <= 1'b1;
                waddr <= cell_addr(EP_R + 1, EP_C + PARTY_DC + si);
                wdata <= e_party_ch;
                if (si == SLOTS - 1) begin si <= 4'd0; phase <= P_PPARTY; end
                else                       si <= si + 4'd1;
            end

            P_PPARTY: begin
                we    <= 1'b1;
                waddr <= cell_addr(PP_R + 1, PP_C + PARTY_DC + si);
                wdata <= p_party_ch;
                if (si == SLOTS - 1) begin
                    si    <= 4'd0;
                    mrow  <= 2'd0;
                    phase <= snap_menu_active ? P_MENU : P_MSG;
                
                    mstate <= M_EVAL;
                    tok    <= 3'd0;
                    ci     <= 4'd0;
                    mline  <= 3'd0;
                    mcol   <= 6'd0;
                end else begin
                    si <= si + 4'd1;
                end
            end

           
            P_MENU: begin
                we <= 1'b1;
                if (si == 4'd0) begin
                    waddr <= cell_addr(MENU_R + {4'd0, mrow[1]},
                                       MSG_C + MENU_CUR_DC + grid_dc);
                    wdata <= (mrow == s_menu_cursor) ? G_ARROW : G_BLANK;
                end else begin
                    waddr <= cell_addr(MENU_R + {4'd0, mrow[1]},
                                       MSG_C + MENU_NAME_DC + grid_dc
                                       + {2'd0, (si - 4'd1)});
                    wdata <= ((si - 4'd1) < menu_mv_len) ? menu_mv_ch : G_BLANK;
                end

                if (si == MOVE_W) begin
                    si <= 4'd0;
                    if (mrow == 2'd3) begin
                        phase  <= P_MSG;
                        mstate <= M_EVAL;
                        tok    <= 3'd0;
                        ci     <= 4'd0;
                        mline  <= 3'd0;
                        mcol   <= 6'd0;
                    end else begin
                        mrow <= mrow + 2'd1;
                    end
                end else begin
                    si <= si + 4'd1;
                end
            end

            P_MSG: begin
                case (mstate)

                M_EVAL: begin
                    if (tkind == KIND_END || mline >= MSG_LINES) begin
                        phase <= P_IDLE;            // pass complete
                    end else if (tok_len == 5'd0) begin
                        tok <= tok + 3'd1;          // empty token: skip it
                    end else if (wrap) begin
                        mline <= mline + 3'd1;      // start a new line and
                        mcol  <= 6'd0;              // drop the leading space
                    end else if (tspace && mcol != 6'd0) begin
                        mstate <= M_SPACE;
                    end else begin
                        ci     <= 4'd0;
                        mstate <= M_CHAR;
                    end
                end

                M_SPACE: begin
                    we     <= 1'b1;
                    waddr  <= cell_addr(MSG_R + MSG_TEXT_DR + mline,
                                        MSG_C + MSG_TEXT_DC + mcol);
                    wdata  <= G_BLANK;
                    mcol   <= mcol + 6'd1;
                    ci     <= 4'd0;
                    mstate <= M_CHAR;
                end

                M_CHAR: begin
                    we    <= 1'b1;
                    waddr <= cell_addr(MSG_R + MSG_TEXT_DR + mline,
                                       MSG_C + MSG_TEXT_DC + mcol);
                    wdata <= tok_ch;

                    if (({1'b0, ci} + 5'd1) == tok_len) begin
                        tok    <= tok + 3'd1;       
                        ci     <= 4'd0;
                        mcol   <= mcol + 6'd1;
                        mstate <= M_EVAL;
                    end else if (({1'b0, mcol} + 7'd1) >= msg_tw) begin
                        mline <= mline + 3'd1;      
                        mcol  <= 6'd0;
                        ci    <= ci + 4'd1;
                    end else begin
                        mcol <= mcol + 6'd1;
                        ci   <= ci + 4'd1;
                    end
                end

                default: mstate <= M_EVAL;
                endcase
            end

            default: phase <= P_IDLE;
            endcase
        end
    end

endmodule
