`timescale 1ns / 1ps
module min(
    input wire a,
    input wire b,
    input wire c,
    output wire result
);
wire result1;
    assign result1 = (a & b) | (b & c) | (a & c);//inline alwways better dont call maj here.....tested
    assign result = ~ result1;
endmodule