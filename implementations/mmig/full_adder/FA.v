`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire op1, comp_cin;

  maj maj_gate1(.a(a), .b(b), .c(cin), .result(cout));
  NOT not_gate1(.a(cin), .inverted(comp_cin));
  min min_gate1(.a(a), .b(b), .c(comp_cin), .result(op1));
  min min_gate2(.a(comp_cin), .b(op1), .c(cout), .result(sum));
endmodule
