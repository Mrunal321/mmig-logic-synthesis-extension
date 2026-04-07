`timescale 1ns / 1ps
module xor_maj(
   input x,
   input y,
   output op            
    );
    
//    wire maj_A, maj_B, xn,yn;
//    NOT inv0(.a(x),.inverted(xn));
//    NOT inv1(.a(y),.inverted(yn));
//    //this combination is same for MIG and mMIG so can use this in mMIG
//    maj maj1 (.a(xn), .b(y), .c(1'b0), .result(maj_A));
//    maj maj2 (.a(x), .b(yn), .c(1'b0), .result(maj_B));
//    maj maj3 (.a(maj_A), .b(maj_B), .c(1'b1), .result(op));
    
    
    wire min_A, min_B, xn;
    NOT inv0(.a(x),.inverted(xn));
    
    min min1 (.a(x), .b(y), .c(1'b1), .result(min_A));
    min min2 (.a(xn), .b(y), .c(1'b0), .result(min_B));
    min min3 (.a(min_A), .b(min_B), .c(y), .result(op));
    
    endmodule