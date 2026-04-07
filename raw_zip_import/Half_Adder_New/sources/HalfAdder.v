//`timescale 1ns / 1ps

// module HA(
//   input wire a,
//   input wire b,
//   output wire sum,
//   output wire carry
//   );
////(* KEEP_HIERARCHY = "true" *)
//wire op1, op2;
////AOIG
////(* DONT_TOUCH = "true" *) wire an_d, bn_d;
////assign an_d = a;
////assign bn_d = b;

////NOT not_gate1(.a(an_d), .inverted(an));
////NOT not_gate2(.a(bn_d), .inverted(bn));

////    AND and_gate1 (.a(an), .b(b), .result(op1));  
////    AND and_gate2 (.a(a), .b(bn), .result(op2));
////    OR or_gate1 (.a(op1), .b(op2), .result(sum));
    
////    AND and_gate3 (.a(a), .b(b), .result(carry));   


//    //MIG

//    maj maj_gate1 (.a(a), .b(b), .c(1'b0), .result(carry));  
//    maj maj_gate2 (.a(a), .b(b), .c(1), .result(op1));
//    NOT not_gate1(.a(carry), .inverted(comp_carry));
//    maj maj_gate3 (.a(comp_carry), .b(op1), .c(1'b0), .result(sum));


 
//////    //mMIG
////    maj maj_gate1 (.a(a), .b(b), .c(1'b0), .result(carry));  
////    min min_gate1 (.a(a), .b(b), .c(1'b1), .result(op1));
////    min min_gate2 (.a(carry), .b(op1), .c(1'b1), .result(sum));
    

//endmodule


`timescale 1ns / 1ps

module HA(
  input  wire a,
  input  wire b,
  output wire sum,
  output wire carry
);

//MIG
  // internal nets
//  wire op1;

//  // We'll protect comp_carry so tools don't re-absorb it.
//  (* keep = "true", dont_touch = "true" *) wire comp_carry;


//  maj maj_gate1 (.a(a), .b(b), .c(1'b0), .result(carry));
//  maj maj_gate2 (.a(a), .b(b), .c(1'b1), .result(op1));
//  (* dont_touch = "true" *)
//  NOT not_gate1 (.a(carry), .inverted(comp_carry));

//  maj maj_gate3 (.a(comp_carry), .b(op1), .c(1'b0), .result(sum));
  
  
//mMIG

     wire op1;
    maj maj_gate1 (.a(a), .b(b), .c(1'b0), .result(carry));  
    min min_gate1 (.a(a), .b(b), .c(1'b1), .result(op1));
    min min_gate2 (.a(carry), .b(op1), .c(1'b1), .result(sum));
    
    
  //AOIG
//wire op1, op2;
//(* keep = "true", dont_touch = "true" *) wire an_d;
//(* keep = "true", dont_touch = "true" *) wire bn_d;

//assign an_d = a;
// (* dont_touch = "true" *)
//assign bn_d = b;


// (* dont_touch = "true" *)
//NOT not_gate1(.a(an_d), .inverted(an));

// (* dont_touch = "true" *)
//NOT not_gate2(.a(bn_d), .inverted(bn));

//    AND and_gate1 (.a(an), .b(b), .result(op1));  
//    AND and_gate2 (.a(a), .b(bn), .result(op2));
//    OR or_gate1 (.a(op1), .b(op2), .result(sum));
    
//    AND and_gate3 (.a(a), .b(b), .result(carry));   


endmodule