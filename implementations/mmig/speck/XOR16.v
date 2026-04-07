`timescale 1ns / 1ps

module XOR16(
  input wire [15:0] in0,
  input wire [15:0] in1,
  output wire [15:0] op
);

  xor_mmig x0(.x(in0[0]), .y(in1[0]), .op(op[0]));
  xor_mmig x1(.x(in0[1]), .y(in1[1]), .op(op[1]));
  xor_mmig x2(.x(in0[2]), .y(in1[2]), .op(op[2]));
  xor_mmig x3(.x(in0[3]), .y(in1[3]), .op(op[3]));
  xor_mmig x4(.x(in0[4]), .y(in1[4]), .op(op[4]));
  xor_mmig x5(.x(in0[5]), .y(in1[5]), .op(op[5]));
  xor_mmig x6(.x(in0[6]), .y(in1[6]), .op(op[6]));
  xor_mmig x7(.x(in0[7]), .y(in1[7]), .op(op[7]));
  xor_mmig x8(.x(in0[8]), .y(in1[8]), .op(op[8]));
  xor_mmig x9(.x(in0[9]), .y(in1[9]), .op(op[9]));
  xor_mmig x10(.x(in0[10]), .y(in1[10]), .op(op[10]));
  xor_mmig x11(.x(in0[11]), .y(in1[11]), .op(op[11]));
  xor_mmig x12(.x(in0[12]), .y(in1[12]), .op(op[12]));
  xor_mmig x13(.x(in0[13]), .y(in1[13]), .op(op[13]));
  xor_mmig x14(.x(in0[14]), .y(in1[14]), .op(op[14]));
  xor_mmig x15(.x(in0[15]), .y(in1[15]), .op(op[15]));
endmodule
