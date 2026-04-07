`timescale 1ns / 1ps

module marx2(
  input [31:0] in,
  output [7:0] out0,
  output [7:0] out1,
  output [7:0] out2,
  output [7:0] out3
);
  wire [7:0] in0, in1, in2, in3;
  wire [7:0] s_in0, s_in1, s_in2, s_in3;
  wire [7:0] t_in3, t_in2, t_in1, t_in0;

  assign in3 = in[31:24];
  assign in2 = in[23:16];
  assign in1 = in[15:8];
  assign in0 = in[7:0];

  assign s_in3 = {in3[6:0], in3[7]};
  assign s_in2 = {in2[5:0], in2[7:6]};
  assign s_in1 = {in1[0], in1[7:1]};
  assign s_in0 = {in0[4:0], in0[7:5]};

  Adder add_stage3(.A(s_in3), .B(in2), .out(t_in3));
  XOR8 xor0(.in0(s_in2), .in1(t_in3), .op(t_in2));
  Adder add_stage1(.A(s_in1), .B(in0), .out(t_in1));
  XOR8 xor1(.in0(s_in0), .in1(t_in1), .op(t_in0));

  assign out0 = t_in0;
  assign out1 = t_in1;
  assign out2 = t_in2;
  assign out3 = t_in3;
endmodule
