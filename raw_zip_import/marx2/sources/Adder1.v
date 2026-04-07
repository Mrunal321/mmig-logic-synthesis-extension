
//`timescale 1ns / 1ps
////`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/MIG_Adder.v"
////`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/AOIG_Adder.v"
////`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/mMIG_Adder.v"
//module Adder1(
//    //input wire clk,          
//    //input wire reset,       
//    //input wire start,        
//    input wire [7:0] A,     
//    input wire [7:0] B,     
//    output wire [7:0] AOIG_Result,//,
//    output wire [7:0] mMIG_Result,
//    output wire [7:0] MIG_Result
////    output reg done          
//);

//    wire [7:0] Temp_AOIG_Result;
//    wire [7:0] Temp_mMIG_Result;
//    wire [7:0] Temp_AOIG_Cout;
//    wire [7:0] Temp_mMIG_Cout;
    
//    wire [7:0] Temp_MIG_Result;
//    wire [7:0] Temp_MIG_Cout;



//    AOIG_Adder A0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_AOIG_Result[0]), .Cout(Temp_AOIG_Cout[0]));
//    AOIG_Adder A1(.A(A[1]), .B(B[1]), .Cin(Temp_AOIG_Cout[0]), .Sum(Temp_AOIG_Result[1]), .Cout(Temp_AOIG_Cout[1]));
//    AOIG_Adder A2(.A(A[2]), .B(B[2]), .Cin(Temp_AOIG_Cout[1]), .Sum(Temp_AOIG_Result[2]), .Cout(Temp_AOIG_Cout[2]));
//    AOIG_Adder A3(.A(A[3]), .B(B[3]), .Cin(Temp_AOIG_Cout[2]), .Sum(Temp_AOIG_Result[3]), .Cout(Temp_AOIG_Cout[3]));
//    AOIG_Adder A4(.A(A[4]), .B(B[4]), .Cin(Temp_AOIG_Cout[3]), .Sum(Temp_AOIG_Result[4]), .Cout(Temp_AOIG_Cout[4]));
//    AOIG_Adder A5(.A(A[5]), .B(B[5]), .Cin(Temp_AOIG_Cout[4]), .Sum(Temp_AOIG_Result[5]), .Cout(Temp_AOIG_Cout[5]));
//    AOIG_Adder A6(.A(A[6]), .B(B[6]), .Cin(Temp_AOIG_Cout[5]), .Sum(Temp_AOIG_Result[6]), .Cout(Temp_AOIG_Cout[6]));
//    AOIG_Adder A7(.A(A[7]), .B(B[7]), .Cin(Temp_AOIG_Cout[6]), .Sum(Temp_AOIG_Result[7]), .Cout(Temp_AOIG_Cout[7]));
//    assign AOIG_Result[7:0] = Temp_AOIG_Result[7:0];
    
    
//    MIG_Adder MA0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_MIG_Result[0]), .Cout(Temp_MIG_Cout[0]));
//    MIG_Adder MA1(.A(A[1]), .B(B[1]), .Cin(Temp_MIG_Cout[0]), .Sum(Temp_MIG_Result[1]), .Cout(Temp_MIG_Cout[1]));
//    MIG_Adder MA2(.A(A[2]), .B(B[2]), .Cin(Temp_MIG_Cout[1]), .Sum(Temp_MIG_Result[2]), .Cout(Temp_MIG_Cout[2]));
//    MIG_Adder MA3(.A(A[3]), .B(B[3]), .Cin(Temp_MIG_Cout[2]), .Sum(Temp_MIG_Result[3]), .Cout(Temp_MIG_Cout[3]));
//    MIG_Adder MA4(.A(A[4]), .B(B[4]), .Cin(Temp_MIG_Cout[3]), .Sum(Temp_MIG_Result[4]), .Cout(Temp_MIG_Cout[4]));
//    MIG_Adder MA5(.A(A[5]), .B(B[5]), .Cin(Temp_MIG_Cout[4]), .Sum(Temp_MIG_Result[5]), .Cout(Temp_MIG_Cout[5]));
//    MIG_Adder MA6(.A(A[6]), .B(B[6]), .Cin(Temp_MIG_Cout[5]), .Sum(Temp_MIG_Result[6]), .Cout(Temp_MIG_Cout[6]));
//    MIG_Adder MA7(.A(A[7]), .B(B[7]), .Cin(Temp_MIG_Cout[6]), .Sum(Temp_MIG_Result[7]), .Cout(Temp_MIG_Cout[7]));
//    assign MIG_Result[7:0] = Temp_MIG_Result[7:0];
    
//    mMIG_Adder FA0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_mMIG_Result[0]), .Cout(Temp_mMIG_Cout[0]));
//    mMIG_Adder FA1(.A(A[1]), .B(B[1]), .Cin(Temp_mMIG_Cout[0]), .Sum(Temp_mMIG_Result[1]), .Cout(Temp_mMIG_Cout[1]));
//    mMIG_Adder FA2(.A(A[2]), .B(B[2]), .Cin(Temp_mMIG_Cout[1]), .Sum(Temp_mMIG_Result[2]), .Cout(Temp_mMIG_Cout[2]));
//    mMIG_Adder FA3(.A(A[3]), .B(B[3]), .Cin(Temp_mMIG_Cout[2]), .Sum(Temp_mMIG_Result[3]), .Cout(Temp_mMIG_Cout[3]));
//    mMIG_Adder FA4(.A(A[4]), .B(B[4]), .Cin(Temp_mMIG_Cout[3]), .Sum(Temp_mMIG_Result[4]), .Cout(Temp_mMIG_Cout[4]));
//    mMIG_Adder FA5(.A(A[5]), .B(B[5]), .Cin(Temp_mMIG_Cout[4]), .Sum(Temp_mMIG_Result[5]), .Cout(Temp_mMIG_Cout[5]));
//    mMIG_Adder FA6(.A(A[6]), .B(B[6]), .Cin(Temp_mMIG_Cout[5]), .Sum(Temp_mMIG_Result[6]), .Cout(Temp_mMIG_Cout[6]));
//    mMIG_Adder FA7(.A(A[7]), .B(B[7]), .Cin(Temp_mMIG_Cout[6]), .Sum(Temp_mMIG_Result[7]), .Cout(Temp_mMIG_Cout[7]));
//    assign mMIG_Result = Temp_mMIG_Result[7:0];

    
    
    
//endmodule

`timescale 1ns / 1ps

module Adder1(
        
    input wire [7:0] A,     
    input wire [7:0] B,     
    output wire [7:0] AOIG_Result, 
    output wire [7:0] mMIG_Result,
    output wire [7:0] MIG_Result
    //output reg done          
);

    wire [7:0] Temp_AOIG_Result;
    wire [7:0] Temp_mMIG_Result;
    wire [7:0] Temp_AOIG_Cout;
    wire [7:0] Temp_mMIG_Cout;
    wire [7:0] Temp_MIG_Result;
    wire [7:0] Temp_MIG_Cout;

    // AOIG Adder 16-bit implementation
    AOIG_Adder A0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_AOIG_Result[0]), .Cout(Temp_AOIG_Cout[0]));
    AOIG_Adder A1(.A(A[1]), .B(B[1]), .Cin(Temp_AOIG_Cout[0]), .Sum(Temp_AOIG_Result[1]), .Cout(Temp_AOIG_Cout[1]));
    AOIG_Adder A2(.A(A[2]), .B(B[2]), .Cin(Temp_AOIG_Cout[1]), .Sum(Temp_AOIG_Result[2]), .Cout(Temp_AOIG_Cout[2]));
    AOIG_Adder A3(.A(A[3]), .B(B[3]), .Cin(Temp_AOIG_Cout[2]), .Sum(Temp_AOIG_Result[3]), .Cout(Temp_AOIG_Cout[3]));
    AOIG_Adder A4(.A(A[4]), .B(B[4]), .Cin(Temp_AOIG_Cout[3]), .Sum(Temp_AOIG_Result[4]), .Cout(Temp_AOIG_Cout[4]));
    AOIG_Adder A5(.A(A[5]), .B(B[5]), .Cin(Temp_AOIG_Cout[4]), .Sum(Temp_AOIG_Result[5]), .Cout(Temp_AOIG_Cout[5]));
    AOIG_Adder A6(.A(A[6]), .B(B[6]), .Cin(Temp_AOIG_Cout[5]), .Sum(Temp_AOIG_Result[6]), .Cout(Temp_AOIG_Cout[6]));
    AOIG_Adder A7(.A(A[7]), .B(B[7]), .Cin(Temp_AOIG_Cout[6]), .Sum(Temp_AOIG_Result[7]), .Cout(Temp_AOIG_Cout[7]));
    assign AOIG_Result[7:0] = Temp_AOIG_Result[7:0];

    // MIG Adder 16-bit implementation
    MIG_Adder MA0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_MIG_Result[0]), .Cout(Temp_MIG_Cout[0]));
    MIG_Adder MA1(.A(A[1]), .B(B[1]), .Cin(Temp_MIG_Cout[0]), .Sum(Temp_MIG_Result[1]), .Cout(Temp_MIG_Cout[1]));
    MIG_Adder MA2(.A(A[2]), .B(B[2]), .Cin(Temp_MIG_Cout[1]), .Sum(Temp_MIG_Result[2]), .Cout(Temp_MIG_Cout[2]));
    MIG_Adder MA3(.A(A[3]), .B(B[3]), .Cin(Temp_MIG_Cout[2]), .Sum(Temp_MIG_Result[3]), .Cout(Temp_MIG_Cout[3]));
    MIG_Adder MA4(.A(A[4]), .B(B[4]), .Cin(Temp_MIG_Cout[3]), .Sum(Temp_MIG_Result[4]), .Cout(Temp_MIG_Cout[4]));
    MIG_Adder MA5(.A(A[5]), .B(B[5]), .Cin(Temp_MIG_Cout[4]), .Sum(Temp_MIG_Result[5]), .Cout(Temp_MIG_Cout[5]));
    MIG_Adder MA6(.A(A[6]), .B(B[6]), .Cin(Temp_MIG_Cout[5]), .Sum(Temp_MIG_Result[6]), .Cout(Temp_MIG_Cout[6]));
    MIG_Adder MA7(.A(A[7]), .B(B[7]), .Cin(Temp_MIG_Cout[6]), .Sum(Temp_MIG_Result[7]), .Cout(Temp_MIG_Cout[7]));
 
    assign MIG_Result[7:0] = Temp_MIG_Result[7:0];

    // mMIG Adder 16-bit implementation
    mMIG_Adder FA0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(Temp_mMIG_Result[0]), .Cout(Temp_mMIG_Cout[0]));
    mMIG_Adder FA1(.A(A[1]), .B(B[1]), .Cin(Temp_mMIG_Cout[0]), .Sum(Temp_mMIG_Result[1]), .Cout(Temp_mMIG_Cout[1]));
    mMIG_Adder FA2(.A(A[2]), .B(B[2]), .Cin(Temp_mMIG_Cout[1]), .Sum(Temp_mMIG_Result[2]), .Cout(Temp_mMIG_Cout[2]));
    mMIG_Adder FA3(.A(A[3]), .B(B[3]), .Cin(Temp_mMIG_Cout[2]), .Sum(Temp_mMIG_Result[3]), .Cout(Temp_mMIG_Cout[3]));
    mMIG_Adder FA4(.A(A[4]), .B(B[4]), .Cin(Temp_mMIG_Cout[3]), .Sum(Temp_mMIG_Result[4]), .Cout(Temp_mMIG_Cout[4]));
    mMIG_Adder FA5(.A(A[5]), .B(B[5]), .Cin(Temp_mMIG_Cout[4]), .Sum(Temp_mMIG_Result[5]), .Cout(Temp_mMIG_Cout[5]));
    mMIG_Adder FA6(.A(A[6]), .B(B[6]), .Cin(Temp_mMIG_Cout[5]), .Sum(Temp_mMIG_Result[6]), .Cout(Temp_mMIG_Cout[6]));
    mMIG_Adder FA7(.A(A[7]), .B(B[7]), .Cin(Temp_mMIG_Cout[6]), .Sum(Temp_mMIG_Result[7]), .Cout(Temp_mMIG_Cout[7]));
    assign mMIG_Result[7:0] = Temp_mMIG_Result[7:0];

endmodule
