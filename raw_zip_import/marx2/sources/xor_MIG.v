`timescale 1ns / 1ps
module xor_MIG(
   input [7:0]in0,
   input [7:0]in1,
   output [7:0]op
    );
    
//    assign op[0] = (~in0[0] & in1[0])|(in0[0] & ~in1[0]);
//    assign op[1] = (~in0[1] & in1[1])|(in0[1] & ~in1[1]);
//    assign op[2] = (~in0[2] & in1[2])|(in0[2] & ~in1[2]);
//    assign op[3] = (~in0[3] & in1[3])|(in0[3] & ~in1[3]);    
//    assign op[4] = (~in0[4] & in1[4])|(in0[4] & ~in1[4]);
//    assign op[5] = (~in0[5] & in1[5])|(in0[5] & ~in1[5]);
//    assign op[6] = (~in0[6] & in1[6])|(in0[6] & ~in1[6]);
//    assign op[7] = (~in0[7] & in1[7])|(in0[7] & ~in1[7]);    
    
    
    wire [7:0] Temp_result;
    xor_maj xm0(.x(in0[0]), .y(in1[0]), .op(Temp_result[0]));
    xor_maj xm1(.x(in0[1]), .y(in1[1]), .op(Temp_result[1]));
    xor_maj xm2(.x(in0[2]), .y(in1[2]), .op(Temp_result[2]));
    xor_maj xm3(.x(in0[3]), .y(in1[3]), .op(Temp_result[3]));
    xor_maj xm4(.x(in0[4]), .y(in1[4]), .op(Temp_result[4]));
    xor_maj xm5(.x(in0[5]), .y(in1[5]), .op(Temp_result[5]));
    xor_maj xm6(.x(in0[6]), .y(in1[6]), .op(Temp_result[6]));
    xor_maj xm7(.x(in0[7]), .y(in1[7]), .op(Temp_result[7]));
    
    assign op[7:0] = Temp_result[7:0];
    
endmodule