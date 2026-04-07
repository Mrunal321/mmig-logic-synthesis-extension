`timescale 1ns / 1ps

module HA(
   input wire a,
   input wire b,
   output wire sum,
   output wire carry
   );
//(* KEEP_HIERARCHY = "true" *)
wire op1, op2, an, bn;
//AOIG

    NOT not_gate1(.a(a), .inverted(an));
    NOT not_gate2(.a(b), .inverted(bn));

    AND and_gate1 (.a(an), .b(b), .result(op1));  
    AND and_gate2 (.a(a), .b(bn), .result(op2));
    OR or_gate1 (.a(op1), .b(op2), .result(sum));
    AND and_gate3 (.a(a), .b(b), .result(carry));   


    //MIG
//    NOT not_gate1(.a(a), .inverted(an));
//    NOT not_gate2(.a(b), .inverted(bn));

//    maj maj_gate1 (.a(an), .b(b), .c(0), .result(op1));  

//    maj maj_gate2 (.a(a), .b(bn), .c(0), .result(op2));
//    maj maj_gate3 (.a(op1), .b(op2), .c(1), .result(sum));
//    maj maj_gate4 (.a(a), .b(b), .c(0), .result(carry));


 
////    //mMIG
//    maj maj_gate1 (.a(a), .b(b), .c(0), .result(carry));  
//    min min_gate1 (.a(a), .b(b), .c(1), .result(op1));
//    min min_gate2 (.a(carry), .b(op1), .c(1), .result(sum));
    

endmodule


   