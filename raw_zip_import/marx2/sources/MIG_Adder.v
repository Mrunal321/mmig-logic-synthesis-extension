//`timescale 1ns / 1ps
//`include "maj.v"

////Acting as a full adder here , incorporating the functionality of the half-adder
//module MIG_Adder(
//    input wire A,  
//    input wire B,  
//    input wire Cin,  
//    output wire Sum,  
//    output wire Cout  
//);
//    wire op1;
//    wire op2;
//    wire op3;
//    wire comp_cin, comp_A, comp_B;
//    assign comp_cin = ~Cin; 
//    assign comp_A = ~A;
//    assign comp_B = ~B;

//    wire AN, BN, op1, op2;
//    NOT not_gate1(.a(A), .inverted(AN));
//    NOT not_gate2(.a(B), .inverted(BN));
    
//    maj maj1(.a(AN), .b(B), .c(0), .result(Cout));//Cout
    
//    maj maj2(.a(AN), .b(B), .c(Cin), .result(op1));  
//    maj maj3(.a(A), .b(B), .c(comp_cin), .result(op2) );
//    maj maj4(.a(op1), .b(comp_B), .c(op2), .result(Sum));//Sum
    
    
//endmodule


//`timescale 1ns / 1ps
//`include "/home/mrunal/Desktop/Verilog_Programs/marx2/marx2.srcs/sources_1/new/and.v"

module MIG_Adder(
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