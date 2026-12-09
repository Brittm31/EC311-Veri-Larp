`timescale 1ns / 1ps

module btn_debounce_pulse #(
    // 1_000_000 clocks = 10 ms at 100 MHz
    parameter DEBOUNCE_CYCLES = 1000000,
    parameter CNT_W           = 20            
)(
    input      clk,
    input      rst,          // synchronous, active high
    input      btn_raw,      // asynchronous, active high 
    output reg level,        // clean, debounced button level
    output reg pulse         // exactly one clk wide on each 0 -> 1 of "level"
    );

    reg sync0, sync1;
    always @(posedge clk) begin
        if (rst) begin
            sync0 <= 1'b0;
            sync1 <= 1'b0;
        end else begin
            sync0 <= btn_raw;
            sync1 <= sync0;
        end
    end

    reg [CNT_W-1:0] count;
    always @(posedge clk) begin
        if (rst) begin
            count <= {CNT_W{1'b0}};
            level <= 1'b0;
        end else if (sync1 == level) begin
            count <= {CNT_W{1'b0}};                 
        end else if (count == (DEBOUNCE_CYCLES - 1)) begin
            count <= {CNT_W{1'b0}};
            level <= sync1;                         
        end else begin
            count <= count + 1'b1;
        end
    end

    reg level_d;
    always @(posedge clk) begin
        if (rst) begin
            level_d <= 1'b0;
            pulse   <= 1'b0;
        end else begin
            level_d <= level;
            pulse   <= level & ~level_d;
        end
    end

endmodule
