
`timescale 1ns / 1ps
// A hard inverter that maps to a dedicated LUT1 and cannot be absorbed.
// INIT=2'b01 implements O = ~I0 on Xilinx 7-series.

(* keep_hierarchy = "yes" *)
module NOT(
  input  wire a,
  output wire inverted
);
  // This is the physical inverter.
  // dont_touch prevents absorption/merging in implementation.
  (* dont_touch = "true" *)
  LUT1 #(.INIT(2'b01)) INV_LUT (
    .I0(a),
    .O(inverted)
  );
endmodule