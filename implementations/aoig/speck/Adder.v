`timescale 1ns / 1ps

module Adder(
  input wire [15:0] A,
  input wire [15:0] B,
  output wire [15:0] out
);
  wire [15:0] temp_sum;
  wire [15:0] temp_cout;

  AOIG_Adder add0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(temp_sum[0]), .Cout(temp_cout[0]));
  AOIG_Adder add1(.A(A[1]), .B(B[1]), .Cin(temp_cout[0]), .Sum(temp_sum[1]), .Cout(temp_cout[1]));
  AOIG_Adder add2(.A(A[2]), .B(B[2]), .Cin(temp_cout[1]), .Sum(temp_sum[2]), .Cout(temp_cout[2]));
  AOIG_Adder add3(.A(A[3]), .B(B[3]), .Cin(temp_cout[2]), .Sum(temp_sum[3]), .Cout(temp_cout[3]));
  AOIG_Adder add4(.A(A[4]), .B(B[4]), .Cin(temp_cout[3]), .Sum(temp_sum[4]), .Cout(temp_cout[4]));
  AOIG_Adder add5(.A(A[5]), .B(B[5]), .Cin(temp_cout[4]), .Sum(temp_sum[5]), .Cout(temp_cout[5]));
  AOIG_Adder add6(.A(A[6]), .B(B[6]), .Cin(temp_cout[5]), .Sum(temp_sum[6]), .Cout(temp_cout[6]));
  AOIG_Adder add7(.A(A[7]), .B(B[7]), .Cin(temp_cout[6]), .Sum(temp_sum[7]), .Cout(temp_cout[7]));
  AOIG_Adder add8(.A(A[8]), .B(B[8]), .Cin(temp_cout[7]), .Sum(temp_sum[8]), .Cout(temp_cout[8]));
  AOIG_Adder add9(.A(A[9]), .B(B[9]), .Cin(temp_cout[8]), .Sum(temp_sum[9]), .Cout(temp_cout[9]));
  AOIG_Adder add10(.A(A[10]), .B(B[10]), .Cin(temp_cout[9]), .Sum(temp_sum[10]), .Cout(temp_cout[10]));
  AOIG_Adder add11(.A(A[11]), .B(B[11]), .Cin(temp_cout[10]), .Sum(temp_sum[11]), .Cout(temp_cout[11]));
  AOIG_Adder add12(.A(A[12]), .B(B[12]), .Cin(temp_cout[11]), .Sum(temp_sum[12]), .Cout(temp_cout[12]));
  AOIG_Adder add13(.A(A[13]), .B(B[13]), .Cin(temp_cout[12]), .Sum(temp_sum[13]), .Cout(temp_cout[13]));
  AOIG_Adder add14(.A(A[14]), .B(B[14]), .Cin(temp_cout[13]), .Sum(temp_sum[14]), .Cout(temp_cout[14]));
  AOIG_Adder add15(.A(A[15]), .B(B[15]), .Cin(temp_cout[14]), .Sum(temp_sum[15]), .Cout(temp_cout[15]));

  assign out = temp_sum;
endmodule
