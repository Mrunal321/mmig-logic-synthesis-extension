`timescale 1ns / 1ps

module Adder(
  input wire [7:0] A,
  input wire [7:0] B,
  output wire [7:0] out
);
  wire [7:0] temp_sum;
  wire [7:0] temp_cout;

  mMIG_Adder add0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(temp_sum[0]), .Cout(temp_cout[0]));
  mMIG_Adder add1(.A(A[1]), .B(B[1]), .Cin(temp_cout[0]), .Sum(temp_sum[1]), .Cout(temp_cout[1]));
  mMIG_Adder add2(.A(A[2]), .B(B[2]), .Cin(temp_cout[1]), .Sum(temp_sum[2]), .Cout(temp_cout[2]));
  mMIG_Adder add3(.A(A[3]), .B(B[3]), .Cin(temp_cout[2]), .Sum(temp_sum[3]), .Cout(temp_cout[3]));
  mMIG_Adder add4(.A(A[4]), .B(B[4]), .Cin(temp_cout[3]), .Sum(temp_sum[4]), .Cout(temp_cout[4]));
  mMIG_Adder add5(.A(A[5]), .B(B[5]), .Cin(temp_cout[4]), .Sum(temp_sum[5]), .Cout(temp_cout[5]));
  mMIG_Adder add6(.A(A[6]), .B(B[6]), .Cin(temp_cout[5]), .Sum(temp_sum[6]), .Cout(temp_cout[6]));
  mMIG_Adder add7(.A(A[7]), .B(B[7]), .Cin(temp_cout[6]), .Sum(temp_sum[7]), .Cout(temp_cout[7]));

  assign out = temp_sum;
endmodule
