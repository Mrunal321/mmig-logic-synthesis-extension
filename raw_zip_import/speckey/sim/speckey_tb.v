module speckey_tb;

  reg [31:0] in_val;
  wire [15:0] out_left;
  wire [15:0] out_right;
  
  // Instantiate the speckey module
  speckey s1(.in(in_val), .out_left(out_left), .out_right(out_right));

  initial begin 
    // Apply test vector
    #10 in_val = 32'hffffffff;
    #30;
    // Add additional test vectors if needed
    // #30 in_val = 32'd2;
    // #50 in_val = 32'd3;
    
    // Add more test cases here if necessary
  end
  
endmodule
