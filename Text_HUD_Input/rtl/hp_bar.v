`timescale 1ns / 1ps
//
//
module hp_bar #(
    parameter X0      = 48,      
    parameter Y0      = 25,       
    parameter W       = 120,     
    parameter H       = 6,        
    parameter HP_W    = 8        
)(
    input                 clk,
    input                 rst,

    input  [HP_W-1:0]     hp,
    input  [HP_W-1:0]     hp_max,

    input  [8:0]          x,      
    input  [8:0]          y,

    output reg            frame_pix,   
    output reg            fill_pix,    
    output reg            empty_pix,   
    output reg [1:0]      color_sel   
    );

    localparam W_INNER = W - 2;
    localparam H_INNER = H - 2;
   
    localparam NUM_W   = HP_W + 8;

    
    wire [HP_W-1:0] hp_c   = (hp > hp_max) ? hp_max : hp;
    wire            no_max = (hp_max == {HP_W{1'b0}});

   
    reg  [NUM_W-1:0]  num;        
    reg  [NUM_W-1:0]  rem;
    reg  [NUM_W-1:0]  quot;
    reg  [4:0]        bitcnt;
    reg               busy;

    reg  [HP_W-1:0]   hp_seen, max_seen;
    wire              changed = (hp_seen != hp_c) || (max_seen != hp_max);

    reg  [8:0]        fill_w;      

    wire [NUM_W-1:0]  rem_shifted = (rem << 1) | {{(NUM_W-1){1'b0}},
                                                  num[NUM_W-1]};
    wire              fits = (rem_shifted >= {{8{1'b0}}, hp_max});

    
    wire [NUM_W-1:0]  quot_final = (quot << 1) |
                                   {{(NUM_W-1){1'b0}}, (fits ? 1'b1 : 1'b0)};

    always @(posedge clk) begin
        if (rst) begin
            busy     <= 1'b0;
            bitcnt   <= 5'd0;
            num      <= {NUM_W{1'b0}};
            rem      <= {NUM_W{1'b0}};
            quot     <= {NUM_W{1'b0}};
            fill_w   <= 9'd0;
            hp_seen  <= {HP_W{1'b0}};
            max_seen <= {HP_W{1'b0}};
        end else if (!busy) begin
            if (changed) begin
                hp_seen  <= hp_c;
                max_seen <= hp_max;
                if (no_max) begin
                    fill_w <= 9'd0;           
                end else begin
                    num    <= hp_c * W_INNER;  
                    rem    <= {NUM_W{1'b0}};
                    quot   <= {NUM_W{1'b0}};
                    bitcnt <= NUM_W[4:0];
                    busy   <= 1'b1;
                end
            end
        end else begin
           
            if (fits) begin
                rem  <= rem_shifted - {{8{1'b0}}, hp_max};
                quot <= (quot << 1) | {{(NUM_W-1){1'b0}}, 1'b1};
            end else begin
                rem  <= rem_shifted;
                quot <= quot << 1;
            end
            num    <= num << 1;
            bitcnt <= bitcnt - 5'd1;
            if (bitcnt == 5'd1) begin
                busy <= 1'b0;
               
                fill_w <= (quot_final > W_INNER) ? W_INNER[8:0]
                                                 : quot_final[8:0];
            end
        end
    end

    wire [NUM_W-1:0] hp2 = {{(NUM_W-HP_W-1){1'b0}}, hp_c, 1'b0};            
    wire [NUM_W-1:0] hp5 = ({{(NUM_W-HP_W-2){1'b0}}, hp_c, 2'b0})
                           + {{(NUM_W-HP_W){1'b0}}, hp_c};                  
    wire [NUM_W-1:0] mx  = {{(NUM_W-HP_W){1'b0}}, hp_max};

    always @(*) begin
        if (hp_c == {HP_W{1'b0}}) color_sel = 2'd3;      
        else if (hp2 > mx)        color_sel = 2'd0;      
        else if (hp5 > mx)        color_sel = 2'd1;      
        else                      color_sel = 2'd2;      
    end

    wire in_box   = (x >= X0) && (x < X0 + W) && (y >= Y0) && (y < Y0 + H);
    wire in_inner = (x >= X0 + 1) && (x < X0 + 1 + W_INNER) &&
                    (y >= Y0 + 1) && (y < Y0 + 1 + H_INNER);

    wire [8:0] k = x - X0[8:0] - 9'd1;  

    always @(*) begin
        frame_pix = in_box && !in_inner;
        fill_pix  = in_inner && (k < fill_w);
        empty_pix = in_inner && (k >= fill_w);
    end

endmodule
