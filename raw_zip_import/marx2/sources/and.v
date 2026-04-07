`timescale 1ns / 1ps
module AND(
  input wire a,
  input wire b,
  output wire result
    );
//    assign result = a & b;
    maj maj_gate1 (.a(a), .b(b), .c(0), .result(result));  

endmodule