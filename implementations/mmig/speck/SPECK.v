`timescale 1ns / 1ps

module SPECK(
  input [31:0] in,
  output [15:0] left,
  output [15:0] right,
  output [15:0] debug_key
);
  wire [15:0] left_part, right_part, k;
  wire [15:0] r_left, t_left, r_right, s_right, s_left;

  assign k = 16'hFAF5;
  assign left_part = in[31:16];
  assign right_part = in[15:0];
  assign r_right = {right_part[13:0], right_part[15:14]};
  assign r_left = {left_part[6:0], left_part[15:7]};

  Adder add1(.A(r_left), .B(right_part), .out(s_left));
  XOR16 xor1(.in0(s_left), .in1(k), .op(t_left));
  XOR16 xor2(.in0(t_left), .in1(r_right), .op(s_right));

  assign left = t_left;
  assign right = s_right;
  assign debug_key = k;
endmodule
