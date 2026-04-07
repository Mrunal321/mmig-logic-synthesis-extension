`timescale 1ns / 1ps

module xor_maj_tb;
    reg x;
    reg y;
    
    wire op;
    
    xor_maj uut (
        .x(x), 
        .y(y), 
        .op(op)
    );

    initial begin

        x = 0; y = 0;
        #10; 
       
        x = 0; y = 1;
        #10;        
        x = 1; y = 0;
        #10;        
        x = 1; y = 1;
        #10;
        
        $finish;
    end
    
endmodule
