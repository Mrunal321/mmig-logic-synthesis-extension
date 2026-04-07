`timescale 1ns / 1ps

module xor_mmig(
  input wire x,
  input wire y,
  output wire op
);
  wire min_a, min_b, xn;

  NOT inv0(.a(x), .inverted(xn));
  min min1(.a(x), .b(y), .c(1'b1), .result(min_a));
  min min2(.a(xn), .b(y), .c(1'b0), .result(min_b));
  min min3(.a(min_a), .b(min_b), .c(y), .result(op));
endmodule
