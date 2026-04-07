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

module FA(
  input  wire a,
  input  wire b,
  input wire cin,
  output wire sum,
  output wire cout
);

//MIG
//   internal nets
//  wire op1,comp_a,comp_cout;

//  // We'll protect comp_carry so tools don't re-absorb it.
//  (* keep = "true", dont_touch = "true" *) wire comp_a;
//  (* keep = "true", dont_touch = "true" *) wire comp_cout;

//  (* dont_touch = "true" *)
//  NOT not_gate1 (.a(a), .inverted(comp_a));

//  maj maj_gate1 (.a(a), .b(b), .c(cin), .result(cout));
//  maj maj_gate2 (.a(comp_a), .b(b), .c(cin), .result(op1));
//  (* dont_touch = "true" *)
//  NOT not_gate2 (.a(cout), .inverted(comp_cout));

//  maj maj_gate3 (.a(a), .b(op1), .c(comp_cout), .result(sum));
  
  
//mMIG
//     wire op1,comp_cin;
//      (* keep = "true", dont_touch = "true" *) wire comp_cin;
     
     
//    maj maj_gate1 (.a(a), .b(b), .c(cin), .result(cout));  
    
//      (* dont_touch = "true" *)
//    NOT not_gate1 (.a(cin), .inverted(comp_cin));
//    min min_gate1 (.a(a), .b(b), .c(comp_cin), .result(op1));
//    min min_gate2 (.a(comp_cin), .b(op1), .c(cout), .result(sum));
    
    
    
    
    
    
    
  //AOIG

 // Bars of inputs: a_bar, b_bar, cin_bar (x_bar, y_bar, z_bar)
  wire a_bar, b_bar, cin_bar;
  NOT not_a   ( .a(a),   .inverted(a_bar) );
  NOT not_b   ( .a(b),   .inverted(b_bar) );
  NOT not_cin ( .a(cin), .inverted(cin_bar) );

  // Intermediate signals
  wire and1, and2, and3, and4, and5, and6, and7, and8, and9, and10, and11;


  // and(&and1, z, y)  → and1 = cin & b
  AND and_gate1 ( .a(cin),    .b(b),      .result(and1) );

  // and2 = ~and1
  NOT not_and1  ( .a(and1),   .inverted(and2) );

  // and(&and3, z_bar, y_bar) → and3 = cin_bar & b_bar
  AND and_gate3 ( .a(cin_bar), .b(b_bar), .result(and3) );

  // and4 = ~and3
  NOT not_and3  ( .a(and3),   .inverted(and4) );

  // and(&and5, and2, and4)   → and5 = and2 & and4
  AND and_gate5 ( .a(and2),   .b(and4),   .result(and5) );

  // and6 = ~and5
  NOT not_and5  ( .a(and5),   .inverted(and6) );

  // and(&and7, and6, x)      → and7 = and6 & a
  AND and_gate7 ( .a(and6),   .b(a),      .result(and7) );

  // and8 = ~and7
  NOT not_and7  ( .a(and7),   .inverted(and8) );

  // and(&and9, and5, x_bar)  → and9 = and5 & a_bar
  AND and_gate9 ( .a(and5),   .b(a_bar),  .result(and9) );

  // and10 = ~and9
  NOT not_and9  ( .a(and9),   .inverted(and10) );

  // and(&and11, and8, and10) → and11 = and8 & and10
  AND and_gate11( .a(and8),   .b(and10),  .result(and11) );

  // and12 = ~and11
  NOT not_and11 ( .a(and11),  .inverted(sum) );

//cout part
  AND and_gate12( .a(and2),   .b(a_bar),  .result(and12) );
  NOT not_and13 ( .a(and12),  .inverted(and13) ); 

  AND and_gate13( .a(and4),   .b(and13),  .result(cout) );



endmodule