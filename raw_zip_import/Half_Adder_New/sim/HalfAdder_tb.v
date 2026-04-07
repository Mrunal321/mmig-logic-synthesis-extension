`timescale 1ns / 1ps

module HA_tb;
    reg a;
    reg b;
    wire sum;
    wire carry;

    HA uut (
        .a(a), 
        .b(b), 
        .sum(sum), 
        .carry(carry)
    );

    initial begin
//        #10 a = 1; b = 1;
//        #10 a = 1; b = 0;
        #10 a = 0; b = 1;
//        #10 a = 0; b = 0;
    #50;
    $finish;
    end
endmodule