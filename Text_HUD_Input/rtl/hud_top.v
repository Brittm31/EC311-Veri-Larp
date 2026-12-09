`timescale 1ns / 1ps
//
//

module hud_top #(
    
    parameter COLS        = 40,
    parameter ROWS        = 30,
    parameter AW          = 11,

    
    parameter EP_C        = 2,
    parameter EP_R        = 2,
    parameter PP_C        = 21,
    parameter PP_R        = 14,
    parameter PANEL_W     = 18,
    parameter PANEL_H     = 5,
    
    parameter NAME_DC     = 1,
    parameter PARTY_DC    = 11,
    parameter HPN_DC      = 1,
    parameter MSG_C       = 1,     
    parameter MSG_R       = 21,    
    parameter MSG_H       = 8,
    parameter MSG_W       = 38,

    parameter BAR_W       = 104,
    parameter BAR_H       = 6,
    parameter E_BAR_X     = (EP_C + 4) * 8,
    parameter E_BAR_Y     = (EP_R + 2) * 8 + 1,
    parameter P_BAR_X     = (PP_C + 4) * 8,
    parameter P_BAR_Y     = (PP_R + 2) * 8 + 1,

    parameter SLOTS       = 6,
    parameter HP_W        = 8,

    
    parameter [11:0] COL_TEXT   = 12'hFFF,   
    parameter [11:0] COL_PANEL  = 12'h013,   
    parameter [11:0] COL_BFRAME = 12'hFFF,   
    parameter [11:0] COL_TRACK  = 12'h333,  
    parameter [11:0] COL_GREEN  = 12'h0E4,
    parameter [11:0] COL_YELLOW = 12'hEE2,
    parameter [11:0] COL_RED    = 12'hE22
)(
    input                  clk,
    input                  rst,
    input                  frame_start,   

   
    input  [2:0]           p_id,
    input  [2:0]           e_id,
    input  [HP_W-1:0]      p_hp,
    input  [HP_W-1:0]      p_hp_max,
    input  [HP_W-1:0]      e_hp,
    input  [HP_W-1:0]      e_hp_max,
    input  [5:0]           msg_id,
    input  [2:0]           arg_a,
    input  [4:0]           arg_b,
    input  [2:0]           game_state,     
    input  [1:0]           menu_cursor,    
    input  [SLOTS-1:0]     alive_player,
    input  [SLOTS-1:0]     alive_enemy,
    input  [2:0]           active_player,
    input  [2:0]           active_enemy,
    input  [2:0]           team_size,

    
    input  [8:0]           x,             
    input  [8:0]           y,             
    output [11:0]          hud_rgb,       
    output                 hud_on,         
    output [8:0]           hud_x,         
    output [8:0]           hud_y,
    output                 hud_busy       
    );

    localparam LATENCY = 2;                

    
    wire menu_active = (game_state == 3'd1);
    wire show_panels = (game_state != 3'd0);

    
    wire [HP_W-1:0] s_p_hp, s_p_hp_max, s_e_hp, s_e_hp_max;
    wire            s_menu_active, s_show_panels;

    
    wire              we;
    wire [AW-1:0]     waddr, raddr;
    wire [7:0]        wdata, rdata;

    hud_composer #(
        .COLS(COLS), .ROWS(ROWS), .AW(AW),
        .EP_C(EP_C), .EP_R(EP_R), .PP_C(PP_C), .PP_R(PP_R),
        .PANEL_W(PANEL_W), .PANEL_H(PANEL_H),
        .NAME_DC(NAME_DC), .PARTY_DC(PARTY_DC), .HPN_DC(HPN_DC),
        .MSG_C(MSG_C), .MSG_R(MSG_R), .MSG_H(MSG_H), .MSG_W(MSG_W),
        .SLOTS(SLOTS), .HP_W(HP_W)
    ) u_composer (
        .clk(clk), .rst(rst),
        .p_id(p_id), .e_id(e_id),
        .p_hp(p_hp), .p_hp_max(p_hp_max),
        .e_hp(e_hp), .e_hp_max(e_hp_max),
        .msg_id(msg_id), .arg_a(arg_a), .arg_b(arg_b),
        .menu_active(menu_active), .show_panels(show_panels),
        .menu_cursor(menu_cursor),
        .alive_player(alive_player), .alive_enemy(alive_enemy),
        .active_player(active_player), .active_enemy(active_enemy),
        .team_size(team_size),
        .frame_start(frame_start), .busy(hud_busy),
        .we(we), .waddr(waddr), .wdata(wdata),
        .snap_p_hp(s_p_hp), .snap_p_hp_max(s_p_hp_max),
        .snap_e_hp(s_e_hp), .snap_e_hp_max(s_e_hp_max),
        .snap_menu_active(s_menu_active),
        .snap_show_panels(s_show_panels));

    text_buffer #(.COLS(COLS), .ROWS(ROWS), .AW(AW)) u_buffer (
        .clk(clk),
        .we(we), .waddr(waddr), .wdata(wdata),
        .raddr(raddr), .rdata(rdata));

    wire       text_pix, in_range;
    wire [8:0] x_d, y_d;

    text_renderer #(.COLS(COLS), .ROWS(ROWS), .AW(AW)) u_text (
        .clk(clk), .x(x), .y(y),
        .char_addr(raddr), .char_code(rdata),
        .text_pix(text_pix), .x_dly(x_d), .y_dly(y_d),
        .in_range(in_range));

    assign hud_x = x_d;
    assign hud_y = y_d;

    wire e_bar_frame_r, e_bar_fill_r, e_bar_empty_r;
    wire p_bar_frame_r, p_bar_fill_r, p_bar_empty_r;
    wire [1:0] e_bar_col, p_bar_col;

    wire e_bar_frame = e_bar_frame_r & s_show_panels;
    wire e_bar_fill  = e_bar_fill_r  & s_show_panels;
    wire e_bar_empty = e_bar_empty_r & s_show_panels;
    wire p_bar_frame = p_bar_frame_r & s_show_panels;
    wire p_bar_fill  = p_bar_fill_r  & s_show_panels;
    wire p_bar_empty = p_bar_empty_r & s_show_panels;

    hp_bar #(.X0(E_BAR_X), .Y0(E_BAR_Y), .W(BAR_W), .H(BAR_H), .HP_W(HP_W))
        u_ebar (.clk(clk), .rst(rst),
                .hp(s_e_hp), .hp_max(s_e_hp_max), .x(x_d), .y(y_d),
                .frame_pix(e_bar_frame_r), .fill_pix(e_bar_fill_r),
                .empty_pix(e_bar_empty_r), .color_sel(e_bar_col));

    hp_bar #(.X0(P_BAR_X), .Y0(P_BAR_Y), .W(BAR_W), .H(BAR_H), .HP_W(HP_W))
        u_pbar (.clk(clk), .rst(rst),
                .hp(s_p_hp), .hp_max(s_p_hp_max), .x(x_d), .y(y_d),
                .frame_pix(p_bar_frame_r), .fill_pix(p_bar_fill_r),
                .empty_pix(p_bar_empty_r), .color_sel(p_bar_col));

    function in_box_px;
        input [8:0] px, py;
        input integer c0, r0, w, h;
        begin
            in_box_px = (px >= c0*8) && (px < (c0 + w)*8) &&
                        (py >= r0*8) && (py < (r0 + h)*8);
        end
    endfunction

   
    wire panel_hit =
          (s_show_panels & in_box_px(x_d, y_d, EP_C, EP_R, PANEL_W, PANEL_H))
        | (s_show_panels & in_box_px(x_d, y_d, PP_C, PP_R, PANEL_W, PANEL_H))
        | in_box_px(x_d, y_d, MSG_C, MSG_R, MSG_W, MSG_H);

    
    wire bar_any = e_bar_frame | e_bar_fill | e_bar_empty |
                   p_bar_frame | p_bar_fill | p_bar_empty;

    function [11:0] bar_colour;
        input [1:0] sel;
        begin
            case (sel)
                2'd0:    bar_colour = COL_GREEN;
                2'd1:    bar_colour = COL_YELLOW;
                2'd2:    bar_colour = COL_RED;
                default: bar_colour = COL_TRACK;   
            endcase
        end
    endfunction

    reg [11:0] rgb_r;
    always @(*) begin
        if (text_pix)               rgb_r = COL_TEXT;        
        else if (e_bar_frame |
                 p_bar_frame)       rgb_r = COL_BFRAME;     
        else if (e_bar_fill)        rgb_r = bar_colour(e_bar_col);
        else if (p_bar_fill)        rgb_r = bar_colour(p_bar_col);
        else if (e_bar_empty |
                 p_bar_empty)       rgb_r = COL_TRACK;
        else                        rgb_r = COL_PANEL;       
    end

    assign hud_rgb = rgb_r;
    assign hud_on  = in_range & (text_pix | bar_any | panel_hit);

endmodule
