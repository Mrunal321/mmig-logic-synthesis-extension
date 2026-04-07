`timescale 1ns / 1ps
`include "Adder.v"
module marx2(
   input [31:0] in,
   output [7:0] out0,
   output [7:0] out1,
   output [7:0] out2,
   output [7:0] out3

    );

  wire[7:0] in0, in1, in2, in3;
  wire [7:0] s_in0, s_in1, s_in2, s_in3;
  wire [7:0] t_in3, t_in2, t_in1, t_in0;

  assign in3[7:0] = in[31:24];
  assign in2[7:0] = in[23:16];
  assign in1[7:0] = in[15:8];
  assign in0[7:0] = in[7:0];
  
  assign s_in3[7:0] = {in3[6:0], in3[7]};
  assign s_in2[7:0] = {in2[5:0], in2[7:6]};
  assign s_in1[7:0] = {in1[0], in1[7:1]};
  assign s_in0[7:0] = {in0[4:0], in0[7:5]};
   
  
//  Run for AOIG
  Adder add_stage3(.A(s_in3), .B(in2), .AOIG_Result(t_in3));  
  xor_AOIG xor0(.in0(s_in2), .in1(t_in3), .op(t_in2));
  Adder add_stage1(.A(s_in1), .B(in0), .AOIG_Result(t_in1));
  xor_AOIG xor1(.in0(s_in0), .in1(t_in1), .op(t_in0));
  

////////Run for mMIG
//  Adder add_stage3(.A(s_in3), .B(in2), .MIG_Result(t_in3));
//  xor_MIG xor0(.in0(s_in2), .in1(t_in3), .op(t_in2));
//  Adder add_stage1(.A(s_in1), .B(in0), .MIG_Result(t_in1));
//  xor_MIG xor1(.in0(s_in0), .in1(t_in1), .op(t_in0));




  assign out0[7:0] = t_in0[7:0];
  assign out1[7:0] = t_in1[7:0];
  assign out2[7:0] = t_in2[7:0];
  assign out3[7:0] = t_in3[7:0];
endmodule
