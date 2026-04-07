`timescale 1ns / 1ps

module HA_tb;
    reg a;
    reg b;
    reg cin;
    wire sum;
    wire cout;

    FA uut (
        .a(a), 
        .b(b),
        .cin(cin), 
        .sum(sum), 
        .cout(cout)
    );

    initial begin
        #10 a = 1; b = 1; cin=0;
    #50;
    $finish;
    end
endmodule