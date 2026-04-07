`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.08.2024 20:10:41
// Design Name: 
// Module Name: xor_AOIG16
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


module xor_AOIG16(
   input [15:0]in0,
   input [15:0]in1,
   output [15:0]op
    );
    
//    assign op[0] = (~in0[0] & in1[0])|(in0[0] & ~in1[0]);
//    assign op[1] = (~in0[1] & in1[1])|(in0[1] & ~in1[1]);
//    assign op[2] = (~in0[2] & in1[2])|(in0[2] & ~in1[2]);
//    assign op[3] = (~in0[3] & in1[3])|(in0[3] & ~in1[3]);    
//    assign op[4] = (~in0[4] & in1[4])|(in0[4] & ~in1[4]);
//    assign op[5] = (~in0[5] & in1[5])|(in0[5] & ~in1[5]);
//    assign op[6] = (~in0[6] & in1[6])|(in0[6] & ~in1[6]);
//    assign op[7] = (~in0[7] & in1[7])|(in0[7] & ~in1[7]);    
//    assign op[8] = (~in0[8] & in1[8])|(in0[8] & ~in1[8]);
//    assign op[9] = (~in0[9] & in1[9])|(in0[9] & ~in1[9]);
//    assign op[10] = (~in0[10] & in1[10])|(in0[10] & ~in1[10]);
//    assign op[11] = (~in0[11] & in1[11])|(in0[11] & ~in1[11]);    
//    assign op[12] = (~in0[12] & in1[12])|(in0[12] & ~in1[12]);
//    assign op[13] = (~in0[13] & in1[13])|(in0[13] & ~in1[13]);
//    assign op[14] = (~in0[14] & in1[14])|(in0[14] & ~in1[14]);
//    assign op[15] = (~in0[15] & in1[15])|(in0[15] & ~in1[15]); 
    
    
NOT inv0(.a(in0[0]), .inverted(in0b0));
NOT inv1(.a(in0[1]), .inverted(in0b1));
NOT inv2(.a(in0[2]), .inverted(in0b2));
NOT inv3(.a(in0[3]), .inverted(in0b3));
NOT inv4(.a(in0[4]), .inverted(in0b4));
NOT inv5(.a(in0[5]), .inverted(in0b5));
NOT inv6(.a(in0[6]), .inverted(in0b6));
NOT inv7(.a(in0[7]), .inverted(in0b7));
NOT inv8(.a(in0[8]), .inverted(in0b8));
NOT inv9(.a(in0[9]), .inverted(in0b9));
NOT inv10(.a(in0[10]), .inverted(in0b10));
NOT inv11(.a(in0[11]), .inverted(in0b11));
NOT inv12(.a(in0[12]), .inverted(in0b12));
NOT inv13(.a(in0[13]), .inverted(in0b13));
NOT inv14(.a(in0[14]), .inverted(in0b14));
NOT inv15(.a(in0[15]), .inverted(in0b15));

NOT inv24(.a(in1[0]), .inverted(in1b0));
NOT inv25(.a(in1[1]), .inverted(in1b1));
NOT inv26(.a(in1[2]), .inverted(in1b2));
NOT inv27(.a(in1[3]), .inverted(in1b3));
NOT inv28(.a(in1[4]), .inverted(in1b4));
NOT inv29(.a(in1[5]), .inverted(in1b5));
NOT inv30(.a(in1[6]), .inverted(in1b6));
NOT inv31(.a(in1[7]), .inverted(in1b7));
NOT inv16(.a(in1[8]), .inverted(in1b8));
NOT inv17(.a(in1[9]), .inverted(in1b9));
NOT inv18(.a(in1[10]), .inverted(in1b10));
NOT inv19(.a(in1[11]), .inverted(in1b11));
NOT inv20(.a(in1[12]), .inverted(in1b12));
NOT inv21(.a(in1[13]), .inverted(in1b13));
NOT inv22(.a(in1[14]), .inverted(in1b14));
NOT inv23(.a(in1[15]), .inverted(in1b15));

AND and1(.a(in0b0), .b(in1[0]), .result(temp1));
AND and2(.a(in0[0]), .b(in1b0), .result(temp2));
OR  or1(.a(temp1), .b(temp2), .result(op[0]));

AND and3(.a(in0b1), .b(in1[1]), .result(temp3));
AND and4(.a(in0[1]), .b(in1b1), .result(temp4));
OR  or2(.a(temp3), .b(temp4), .result(op[1]));

AND and5(.a(in0b2), .b(in1[2]), .result(temp5));
AND and6(.a(in0[2]), .b(in1b2), .result(temp6));
OR  or3(.a(temp6), .b(temp5), .result(op[2]));

AND and7(.a(in0b3), .b(in1[3]), .result(temp7));
AND and8(.a(in0[3]), .b(in1b3), .result(temp8));
OR  or4(.a(temp7), .b(temp8), .result(op[3]));

AND and9(.a(in0b4), .b(in1[4]), .result(temp9));
AND and10(.a(in0[4]), .b(in1b4), .result(temp10));
OR  or5(.a(temp9), .b(temp10), .result(op[4]));

AND and11(.a(in0b5), .b(in1[5]), .result(temp11));
AND and12(.a(in0[5]), .b(in1b5), .result(temp12));
OR  or6(.a(temp11), .b(temp12), .result(op[5]));

AND and13(.a(in0b6), .b(in1[6]), .result(temp13));
AND and14(.a(in0[6]), .b(in1b6), .result(temp14));
OR  or7(.a(temp13), .b(temp14), .result(op[6]));

AND and15(.a(in0b7), .b(in1[7]), .result(temp15));
AND and16(.a(in0[7]), .b(in1b7), .result(temp16));
OR  or8(.a(temp15), .b(temp16), .result(op[7]));

AND and17(.a(in0b8), .b(in1[8]), .result(temp17));
AND and18(.a(in0[8]), .b(in1b8), .result(temp18));
OR  or9(.a(temp17), .b(temp18), .result(op[8]));

AND and19(.a(in0b9), .b(in1[9]), .result(temp19));
AND and20(.a(in0[9]), .b(in1b9), .result(temp20));
OR  or10(.a(temp19), .b(temp20), .result(op[9]));

AND and21(.a(in0b10), .b(in1[10]), .result(temp21));
AND and22(.a(in0[10]), .b(in1b10), .result(temp22));
OR  or11(.a(temp21), .b(temp22), .result(op[10]));

AND and23(.a(in0b11), .b(in1[11]), .result(temp23));
AND and24(.a(in0[11]), .b(in1b11), .result(temp24));
OR  or12(.a(temp23), .b(temp24), .result(op[11]));

AND and25(.a(in0b12), .b(in1[12]), .result(temp25));
AND and26(.a(in0[12]), .b(in1b12), .result(temp26));
OR  or13(.a(temp25), .b(temp26), .result(op[12]));

AND and27(.a(in0b13), .b(in1[13]), .result(temp27));
AND and28(.a(in0[13]), .b(in1b13), .result(temp28));
OR  or14(.a(temp27), .b(temp28), .result(op[13]));

AND and29(.a(in0b14), .b(in1[14]), .result(temp29));
AND and30(.a(in0[14]), .b(in1b14), .result(temp30));
OR  or15(.a(temp29), .b(temp30), .result(op[14]));

AND and31(.a(in0b15), .b(in1[15]), .result(temp31));
AND and32(.a(in0[15]), .b(in1b15), .result(temp32));
OR  or16(.a(temp31), .b(temp32), .result(op[15]));

    
    
    //USE THIS FOR THE mMIG and MIG
    
//    wire [15:0] Temp_result;
//    xor_maj xm0(.x(in0[0]), .y(in1[0]), .op(Temp_result[0]));
//    xor_maj xm1(.x(in0[1]), .y(in1[1]), .op(Temp_result[1]));
//    xor_maj xm2(.x(in0[2]), .y(in1[2]), .op(Temp_result[2]));
//    xor_maj xm3(.x(in0[3]), .y(in1[3]), .op(Temp_result[3]));
//    xor_maj xm4(.x(in0[4]), .y(in1[4]), .op(Temp_result[4]));
//    xor_maj xm5(.x(in0[5]), .y(in1[5]), .op(Temp_result[5]));
//    xor_maj xm6(.x(in0[6]), .y(in1[6]), .op(Temp_result[6]));
//    xor_maj xm7(.x(in0[7]), .y(in1[7]), .op(Temp_result[7]));
//    xor_maj xm8(.x(in0[8]), .y(in1[8]), .op(Temp_result[8]));
//    xor_maj xm9(.x(in0[9]), .y(in1[9]), .op(Temp_result[9]));
//    xor_maj xm10(.x(in0[10]), .y(in1[10]), .op(Temp_result[10]));
//    xor_maj xm11(.x(in0[11]), .y(in1[11]), .op(Temp_result[11]));
//    xor_maj xm12(.x(in0[12]), .y(in1[12]), .op(Temp_result[12]));
//    xor_maj xm13(.x(in0[13]), .y(in1[13]), .op(Temp_result[13]));
//    xor_maj xm14(.x(in0[14]), .y(in1[14]), .op(Temp_result[14]));
//    xor_maj xm15(.x(in0[15]), .y(in1[15]), .op(Temp_result[15]));
//    assign op[15:0] = Temp_result[15:0];
       
    
endmodule