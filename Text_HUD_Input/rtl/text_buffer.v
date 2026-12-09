`timescale 1ns / 1ps
//
//
module text_buffer #(
    parameter COLS = 40,
    parameter ROWS = 30,
    parameter AW   = 11                
)(
    input                   clk,

    input                   we,       
    input      [AW-1:0]     waddr,
    input      [7:0]        wdata,

    input      [AW-1:0]     raddr,
    output reg [7:0]        rdata        
    );

    reg [7:0] mem [0:COLS*ROWS-1];

  
    integer i;
    initial begin
        for (i = 0; i < COLS*ROWS; i = i + 1)
            mem[i] = 8'h20;
    end

    always @(posedge clk)
        if (we)
            mem[waddr] <= wdata;

    always @(posedge clk)
        rdata <= mem[raddr];

endmodule
