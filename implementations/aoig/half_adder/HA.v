`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1, op2, an, bn;

  NOT not_gate1(.a(a), .inverted(an));
  NOT not_gate2(.a(b), .inverted(bn));
  AND and_gate1(.a(an), .b(b), .result(op1));
  AND and_gate2(.a(a), .b(bn), .result(op2));
  OR or_gate1(.a(op1), .b(op2), .result(sum));
  AND and_gate3(.a(a), .b(b), .result(carry));
endmodule
