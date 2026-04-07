`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1;

  maj maj_gate1(.a(a), .b(b), .c(1'b0), .result(carry));
  min min_gate1(.a(a), .b(b), .c(1'b1), .result(op1));
  min min_gate2(.a(carry), .b(op1), .c(1'b1), .result(sum));
endmodule
