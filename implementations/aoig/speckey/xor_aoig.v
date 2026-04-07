`timescale 1ns / 1ps

module xor_aoig(
  input wire x,
  input wire y,
  output wire op
);
  wire xn, yn, t1, t2;

  NOT inv0(.a(x), .inverted(xn));
  NOT inv1(.a(y), .inverted(yn));
  AND and1(.a(xn), .b(y), .result(t1));
  AND and2(.a(x), .b(yn), .result(t2));
  OR or1(.a(t1), .b(t2), .result(op));
endmodule
