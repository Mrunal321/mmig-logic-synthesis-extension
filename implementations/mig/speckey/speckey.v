`timescale 1ns / 1ps

module speckey(
  input [31:0] in,
  output [15:0] out_right,
  output [15:0] out_left
);
  wire [15:0] left, right;
  wire [15:0] t_left, t_left2, t_right, t_right2;

  assign left = in[31:16];
  assign right = in[15:0];
  assign t_left = {left[6:0], left[15:7]};
  assign t_right = {right[13:0], right[15:14]};

  Adder add16_1(.A(t_left), .B(right), .out(t_left2));
  XOR16 xor16_1(.in0(t_left2), .in1(t_right), .op(t_right2));

  assign out_left = t_left2;
  assign out_right = t_right2;
endmodule
