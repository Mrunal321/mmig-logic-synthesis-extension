`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire a_bar, b_bar, cin_bar;
  wire and1, and2, and3, and4, and5, and6, and7, and8, and9, and10, and11, and12, and13;

  NOT not_a(.a(a), .inverted(a_bar));
  NOT not_b(.a(b), .inverted(b_bar));
  NOT not_cin(.a(cin), .inverted(cin_bar));

  AND and_gate1(.a(cin), .b(b), .result(and1));
  NOT not_and1(.a(and1), .inverted(and2));
  AND and_gate3(.a(cin_bar), .b(b_bar), .result(and3));
  NOT not_and3(.a(and3), .inverted(and4));
  AND and_gate5(.a(and2), .b(and4), .result(and5));
  NOT not_and5(.a(and5), .inverted(and6));
  AND and_gate7(.a(and6), .b(a), .result(and7));
  NOT not_and7(.a(and7), .inverted(and8));
  AND and_gate9(.a(and5), .b(a_bar), .result(and9));
  NOT not_and9(.a(and9), .inverted(and10));
  AND and_gate11(.a(and8), .b(and10), .result(and11));
  NOT not_and11(.a(and11), .inverted(sum));

  AND and_gate12(.a(and2), .b(a_bar), .result(and12));
  NOT not_and13(.a(and12), .inverted(and13));
  AND and_gate13(.a(and4), .b(and13), .result(cout));
endmodule
