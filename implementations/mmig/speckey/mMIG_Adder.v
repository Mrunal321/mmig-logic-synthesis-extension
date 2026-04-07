`timescale 1ns / 1ps

module mMIG_Adder(
  input wire A,
  input wire B,
  input wire Cin,
  output wire Sum,
  output wire Cout
);
  wire sum1, c1, c2;

  HA ha1(.a(A), .b(B), .sum(sum1), .carry(c1));
  HA ha2(.a(sum1), .b(Cin), .sum(Sum), .carry(c2));
  maj maj_gate(.a(c1), .b(c2), .c(1'b1), .result(Cout));
endmodule
