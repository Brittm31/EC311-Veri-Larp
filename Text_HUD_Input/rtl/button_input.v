`timescale 1ns / 1ps
//
//
module button_input #(
    parameter DEBOUNCE_CYCLES = 1000000,   // 10 ms at 100 MHz
    parameter CNT_W           = 20
)(
    input  clk,
    input  rst,              // synchronous, active high

    input  btn_up_raw,       
    input  btn_down_raw,     
    input  btn_select_raw,   
    input  btn_back_raw,     

    output btn_up,           
    output btn_down,
    output btn_select,
    output btn_back,

    output btn_up_level,    
    output btn_down_level,
    output btn_select_level,
    output btn_back_level
    );

    btn_debounce_pulse #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .CNT_W(CNT_W))
        u_up    (.clk(clk), .rst(rst), .btn_raw(btn_up_raw),
                 .level(btn_up_level),     .pulse(btn_up));

    btn_debounce_pulse #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .CNT_W(CNT_W))
        u_down  (.clk(clk), .rst(rst), .btn_raw(btn_down_raw),
                 .level(btn_down_level),   .pulse(btn_down));

    btn_debounce_pulse #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .CNT_W(CNT_W))
        u_sel   (.clk(clk), .rst(rst), .btn_raw(btn_select_raw),
                 .level(btn_select_level), .pulse(btn_select));

    btn_debounce_pulse #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES), .CNT_W(CNT_W))
        u_back  (.clk(clk), .rst(rst), .btn_raw(btn_back_raw),
                 .level(btn_back_level),   .pulse(btn_back));

endmodule
