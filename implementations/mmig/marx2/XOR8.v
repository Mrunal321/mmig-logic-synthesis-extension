`timescale 1ns / 1ps

module XOR8(
  input wire [7:0] in0,
  input wire [7:0] in1,
  output wire [7:0] op
);

  xor_mmig x0(.x(in0[0]), .y(in1[0]), .op(op[0]));
  xor_mmig x1(.x(in0[1]), .y(in1[1]), .op(op[1]));
  xor_mmig x2(.x(in0[2]), .y(in1[2]), .op(op[2]));
  xor_mmig x3(.x(in0[3]), .y(in1[3]), .op(op[3]));
  xor_mmig x4(.x(in0[4]), .y(in1[4]), .op(op[4]));
  xor_mmig x5(.x(in0[5]), .y(in1[5]), .op(op[5]));
  xor_mmig x6(.x(in0[6]), .y(in1[6]), .op(op[6]));
  xor_mmig x7(.x(in0[7]), .y(in1[7]), .op(op[7]));
endmodule
