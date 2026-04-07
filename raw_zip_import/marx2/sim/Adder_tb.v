`timescale 1ns / 1ps
//`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/Adder.v"

module Adder_tb;

    reg [7:0] A;
    reg [7:0] B;
    wire [7:0] AOIG_Result;
    wire [7:0] MIG_Result;
    wire [7:0] mMIG_Result;

    Adder dut (
        .A(A), 
        .B(B), 
        .AOIG_Result(AOIG_Result),
        .MIG_Result(MIG_Result),
        .mMIG_Result(mMIG_Result)
    );

    initial begin
       #10 A = 8'b11; B = 8'b11; 
    end

endmodule
