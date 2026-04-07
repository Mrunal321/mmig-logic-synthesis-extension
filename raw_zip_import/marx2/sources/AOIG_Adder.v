`timescale 1ns / 1ps
`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/and.v"

module AOIG_Adder(
    input wire A,  
    input wire B,  
    input wire Cin,  
    output wire Sum,  
    output wire Cout  
);

    wire sum1, c1, c2;
    
    HA ha1 (.a(A),.b(B),.sum(sum1),.carry(c1));
    HA ha2 (.a(sum1),.b(Cin),.sum(Sum),.carry(c2));
    
//    OR cout1(.a( c1), .b(c2), .result(Cout));
    maj maj_gate(.a(c1), .b(c2), .c(1), .result(Cout));  

endmodule