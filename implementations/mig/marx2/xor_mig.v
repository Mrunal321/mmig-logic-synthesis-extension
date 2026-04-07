`timescale 1ns / 1ps

module xor_mig(
  input wire x,
  input wire y,
  output wire op
);
  wire maj_a, maj_b, xn, yn;

  NOT inv0(.a(x), .inverted(xn));
  NOT inv1(.a(y), .inverted(yn));
  maj maj1(.a(xn), .b(y), .c(1'b0), .result(maj_a));
  maj maj2(.a(x), .b(yn), .c(1'b0), .result(maj_b));
  maj maj3(.a(maj_a), .b(maj_b), .c(1'b1), .result(op));
endmodule
