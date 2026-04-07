`timescale 1ns / 1ps
module OR(
  input wire a,
  input wire b,
  output wire result
    );
//    assign result = a | b;
    maj maj_gate (.a(a), .b(b), .c(1), .result(result));  

endmodule