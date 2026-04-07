`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire op1, comp_a, comp_cout;

  NOT not_gate1(.a(a), .inverted(comp_a));
  maj maj_gate1(.a(a), .b(b), .c(cin), .result(cout));
  maj maj_gate2(.a(comp_a), .b(b), .c(cin), .result(op1));
  NOT not_gate2(.a(cout), .inverted(comp_cout));
  maj maj_gate3(.a(a), .b(op1), .c(comp_cout), .result(sum));
endmodule
