`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.08.2024 09:32:07
// Design Name: 
// Module Name: xor_AOIG
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module xor_AOIG(
   input [7:0]in0,
   input [7:0]in1,
   output [7:0]op
    );
    wire in0b0,in0b1,in0b2,in0b3,in0b4,in0b5,in0b6,in0b7;
    wire in1b0,in1b1,in1b2,in1b3,in1b4,in1b5,in1b6,in1b7;
    wire temp1, temp2, temp3, temp4, temp5, temp6, temp7, temp8, temp9, temp10, temp11, temp12, temp13, temp14,temp15, temp16;
//    assign op[0] = (~in0[0] & in1[0])|(in0[0] & ~in1[0]);
//    assign op[1] = (~in0[1] & in1[1])|(in0[1] & ~in1[1]);
//    assign op[2] = (~in0[2] & in1[2])|(in0[2] & ~in1[2]);
//    assign op[3] = (~in0[3] & in1[3])|(in0[3] & ~in1[3]);    
//    assign op[4] = (~in0[4] & in1[4])|(in0[4] & ~in1[4]);
//    assign op[5] = (~in0[5] & in1[5])|(in0[5] & ~in1[5]);
//    assign op[6] = (~in0[6] & in1[6])|(in0[6] & ~in1[6]);
//    assign op[7] = (~in0[7] & in1[7])|(in0[7] & ~in1[7]);    
    
    NOT inv0(.a(in0[0]),.inverted(in0b0));
    NOT inv1(.a(in0[1]),.inverted(in0b1));
    NOT inv2(.a(in0[2]),.inverted(in0b2));
    NOT inv3(.a(in0[3]),.inverted(in0b3));
    NOT inv4(.a(in0[4]),.inverted(in0b4));
    NOT inv5(.a(in0[5]),.inverted(in0b5));
    NOT inv6(.a(in0[6]),.inverted(in0b6));
    NOT inv7(.a(in0[7]),.inverted(in0b7));

    NOT inv8(.a(in1[0]),.inverted(in1b0));
    NOT inv9(.a(in1[1]),.inverted(in1b1));
    NOT inv10(.a(in1[2]),.inverted(in1b2));
    NOT inv11(.a(in1[3]),.inverted(in1b3));
    NOT inv12(.a(in1[4]),.inverted(in1b4));
    NOT inv13(.a(in1[5]),.inverted(in1b5));
    NOT inv14(.a(in1[6]),.inverted(in1b6));
    NOT inv15(.a(in1[7]),.inverted(in1b7));
    
    AND and1(.a(in0b0),.b(in1[0]),.result(temp1));
    AND and2(.a(in0[0]),.b(in1b0),.result(temp2));
    OR  or1(.a(temp1),.b(temp2),.result(op[0]));
    
    AND and3(.a(in0b1),.b(in1[1]),.result(temp3));
    AND and4(.a(in0[1]),.b(in1b1),.result(temp4));
    OR  or2(.a(temp3),.b(temp4),.result(op[1]));
    
    AND and5(.a(in0b2),.b(in1[2]),.result(temp5));
    AND and6(.a(in0[2]),.b(in1b2),.result(temp6));
    OR  or3(.a(temp6),.b(temp5),.result(op[2]));
    
    AND and7(.a(in0b3),.b(in1[3]),.result(temp7));
    AND and8(.a(in0[3]),.b(in1b3),.result(temp8));
    OR  or4(.a(temp7),.b(temp8),.result(op[3]));
    
    AND and9(.a(in0b4),.b(in1[4]),.result(temp9));
    AND and10(.a(in0[4]),.b(in1b4),.result(temp10));
    OR  or5(.a(temp9),.b(temp10),.result(op[4]));
    
    AND and11(.a(in0b5),.b(in1[5]),.result(temp11));
    AND and12(.a(in0[5]),.b(in1b5),.result(temp12));
    OR  or6(.a(temp11),.b(temp12),.result(op[5]));
    
    AND and13(.a(in0b6),.b(in1[6]),.result(temp13));
    AND and14(.a(in0[6]),.b(in1b6),.result(temp14));
    OR  or7(.a(temp13),.b(temp14),.result(op[6]));
    
    AND and15(.a(in0b7),.b(in1[7]),.result(temp15));
    AND and16(.a(in0[7]),.b(in1b7),.result(temp16));
    OR  or8(.a(temp15),.b(temp16),.result(op[7]));
    
endmodule