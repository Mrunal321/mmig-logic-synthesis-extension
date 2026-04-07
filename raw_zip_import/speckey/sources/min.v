`timescale 1ns / 1ps
module min(
    input wire a,
    input wire b,
    input wire c,
    output wire result
);
wire temp;
    assign temp = (a & b) | (b & c) | (a & c);
    assign result = ~temp; 
    
endmodule