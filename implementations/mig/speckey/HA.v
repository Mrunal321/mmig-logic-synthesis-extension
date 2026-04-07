`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1, comp_carry;

  maj maj_gate1(.a(a), .b(b), .c(1'b0), .result(carry));
  maj maj_gate2(.a(a), .b(b), .c(1'b1), .result(op1));
  NOT not_gate1(.a(carry), .inverted(comp_carry));
  maj maj_gate3(.a(comp_carry), .b(op1), .c(1'b0), .result(sum));
endmodule
