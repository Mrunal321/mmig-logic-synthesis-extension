`timescale 1ns / 1ps

module tb_marx2;

 reg [31:0] in_val;
 wire [7:0] out0;
 wire [7:0] out1;
 wire [7:0] out2;
 wire [7:0] out3;
 
 marx2 m1(.in(in_val), .out0(out0), .out1(out1), .out2(out2), .out3(out3));

initial begin 
// #10 in_val = 32'b00011101101111110011111100111101;
  #10 in_val = 32'hffffffff;
  #30;
end
endmodule

//`timescale 1ns / 1ps

//module tb_marx2;

//  reg [31:0] in_val;
//  wire [7:0] out0;
//  wire [7:0] out1;
//  wire [7:0] out2;
//  wire [7:0] out3;
//  integer i;
//  integer delay_log;

//  reg [31:0] prev_out0, prev_out1, prev_out2, prev_out3;

//  // Array to hold specific 160 16-bit input values
//  reg [15:0] input_array [0:159]; 

//  // Instantiate the DUT (Device Under Test)
//  marx2 m1(.in(in_val), .out0(out0), .out1(out1), .out2(out2), .out3(out3));

//  initial begin
//    // Open a file to log the delays
//    delay_log = $fopen("/home/mrunal/Desktop/Verilog_Programs/marx2/Results/delay_log1.txt", "w");
//    // Initialize input array with specific values
//    input_array[0] = 32'h2000000;
//    input_array[1] = 32'h2;
//    input_array[2] = 32'h80000000;
//    input_array[3] = 32'h20000000;
//    input_array[4] = 32'h100;
//    input_array[5] = 32'hC0000000;
//    input_array[6] = 32'h201000;
//    input_array[7] = 32'h600000;
//    input_array[8] = 32'h8000002;
//    input_array[9] = 32'h2080;
//    input_array[10] = 32'hC8000000;
//    input_array[11] = 32'h30000001;
//    input_array[12] = 32'h20202000;
//    input_array[13] = 32'h41100000;
//    input_array[14] = 32'h9800000;
//    input_array[15] = 32'h0e000001;
//    input_array[16] = 32'he00001;
//    input_array[17] = 32'h38000001;
//    input_array[18] = 32'hc00c0;
//    input_array[19] = 32'h88081;
//    input_array[20] = 32'h3e000000;
//    input_array[21] = 32'h30007000;
//    input_array[22] = 32'h20044003;
//    input_array[23] = 32'h2000000f;
//    input_array[24] = 32'h208040a0;
//    input_array[25] = 32'h0000003f;
//    input_array[26] = 32'h9000000f;
//    input_array[27] = 32'hf0001001;
//    input_array[28] = 32'h5550;
//    input_array[29] = 32'h90481001;
//    input_array[30] = 32'hc0060e00;
//    input_array[31] = 32'ha0140380;
//    input_array[32] = 32'ha01d0080;
//    input_array[33] = 32'hbc000030;
//    input_array[34] = 32'ha0140230;
//    input_array[35] = 32'h88800078;
//    input_array[36] = 32'h88e00888;
//    input_array[37] = 32'h88888888;
//    input_array[38] = 32'h11111111;
//    input_array[39] = 32'h602061c;
//    input_array[40] = 32'h95207800;
//    input_array[41] = 32'h9500800f;
//    input_array[42] = 32'h953c0800;
//    input_array[43] = 32'h97800700;
//    input_array[44] = 32'hf9500800;
//    input_array[45] = 32'h9500014f;
//    input_array[46] = 32'h95009614;
//    input_array[47] = 32'h401124d9;
//    input_array[48] = 32'h47d0284;
//    input_array[49] = 32'ha8a28160;
//    input_array[50] = 32'he01851e0;
//    input_array[51] = 32'h495803d0;
//    input_array[52] = 32'h20e46883;
//    input_array[53] = 32'h49a0f11;
//    input_array[54] = 32'h40b0331c;
//    input_array[55] = 32'hf501c808;
//    input_array[56] = 32'h00cfaa322;
//    input_array[57] = 32'h845aa322;
//    input_array[58] = 32'h233d8190;
//    input_array[59] = 32'h6a4e8222;
//    input_array[60] = 32'hb4351848;
//    input_array[61] = 32'h3728c4c4;
//    input_array[62] = 32'h86029d56;
//    input_array[63] = 32'h6f89528;
//    input_array[64] = 32'he45034cc;
//    input_array[65] = 32'he960423b;
//    input_array[66] = 32'h89308bd6;
//    input_array[67] = 32'h482c0b6f;
//    input_array[68] = 32'hc241a579;
//    input_array[69] = 32'h543ccd03;
//    input_array[70] = 32'h1398c91b;
//    input_array[71] = 32'hcbe580d8;
//    input_array[72] = 32'h3b3813c9;
//    input_array[73] = 32'hc42b9c74;
//    input_array[74] = 32'hacddc182;
//    input_array[75] = 32'h39c9a2ac;
//    input_array[76] = 32'h1d91bc43;
//    input_array[77] = 32'h5ef4ad;
//    input_array[78] = 32'h34c0539f;
//    input_array[79] = 32'h4bf22d41;
//    input_array[80] = 32'hc06603ff;
//    input_array[81] = 32'hcc3c3c0f;
//    input_array[82] = 32'hccc0d557;
//    input_array[83] = 32'hcccccccc;
//    input_array[84] = 32'he6b56e04;
//    input_array[85] = 32'h4d555555;
//    input_array[86] = 32'h55555555;
//    input_array[87] = 32'hde004dbd;
//    input_array[88] = 32'h215e7275;
//    input_array[89] = 32'hf0f0f0f0;
//    input_array[90] = 32'he34bc552;
//    input_array[91] = 32'h33333333;
//    input_array[92] = 32'hc13aa9ab;
//    input_array[93] = 32'hf0f0f0f;
//    input_array[94] = 32'h8398f59d;
//    input_array[95] = 32'hf654998e;
//    input_array[96] = 32'h6fab9468;
//    input_array[97] = 32'h69cdc8ba;
//    input_array[98] = 32'h69cc781f;
//    input_array[99] = 32'h39c7c23e;
//    input_array[100] = 32'h390c7e1f;
//    input_array[101] = 32'h7d1b8da3;
//    input_array[102] = 32'hccf2f788;
//    input_array[103] = 32'h166e8e5f;
//    input_array[104] = 32'h7bfb092a;
//    input_array[105] = 32'hfb64534d;
//    input_array[106] = 32'h9b5ca32f;
//    input_array[107] = 32'hd707cbe3;
//    input_array[108] = 32'hd8f5fc1c;
//    input_array[109] = 32'hbaff9458;
//    input_array[110] = 32'h8f298ffe;
//    input_array[111] = 32'h8af3d677;
//    input_array[112] = 32'hb7e9a4dd;
//    input_array[113] = 32'hb6f92d73;
//    input_array[114] = 32'h712e2fef;
//    input_array[115] = 32'h7b8f707b;
//    input_array[116] = 32'h7f87fc34;
//    input_array[117] = 32'h9fbbd98d;
//    input_array[118] = 32'hdfc8fdca;
//    input_array[119] = 32'h751f7ebc;
//    input_array[120] = 32'hff6d3569;
//    input_array[121] = 32'h79f67f23;
//    input_array[122] = 32'hfee5e2fa;
//    input_array[123] = 32'hd769cddf;
//    input_array[124] = 32'hfe9fe837;
//    input_array[125] = 32'hfef33ea3;
//    input_array[126] = 32'he36f677b;
//    input_array[127] = 32'h6a9ddfee;
//    input_array[128] = 32'h9fc7e7f1;
//    input_array[129] = 32'hac3ffb3f;
//    input_array[130] = 32'ha377fafe;
//    input_array[131] = 32'h89c3ffff;
//    input_array[132] = 32'hafffa9bc;
//    input_array[133] = 32'he1fc7f7f;
//    input_array[134] = 32'he3fff07f;
//    input_array[135] = 32'hffc57d9f;
//    input_array[136] = 32'hdef87eff;
//    input_array[137] = 32'hdeffeff;
//    input_array[138] = 32'hdeffed6d;
//    input_array[139] = 32'hdfe79ffe;
//    input_array[140] = 32'hc7fcfeff;
//    input_array[141] = 32'hfffed76f;
//    input_array[142] = 32'heddff7bf;
//    input_array[143] = 32'hfdfffefc;
//    input_array[144] = 32'hfdfe7fbf;
//    input_array[145] = 32'hf37fffbf;
//    input_array[146] = 32'hfdfffefc;
//    input_array[147] = 32'h5fdfffff;
//    input_array[148] = 32'hbffefff7;
//    input_array[149] = 32'hbfffffdd;
//    input_array[150] = 32'hff1fffff;
//    input_array[151] = 32'hff7f7fff;
//    input_array[152] = 32'hfbffffbf;
//    input_array[153] = 32'heffdffff;
//    input_array[154] = 32'hbffffffd;
//    input_array[155] = 32'hfbfffeff;
//    input_array[156] = 32'hfffffff7;
//    input_array[157] = 32'hffffbfff;
//    input_array[158] = 32'hfffffffe;
//    input_array[159] = 32'hbfffffff;
//    input_array[160] = 32'hffffffff;


//    // Initialize previous outputs to zero
//    prev_out0 = 0;
//    prev_out1 = 0;
//    prev_out2 = 0;
//    prev_out3 = 0;

//    // Apply the specific 160 inputs by changing the lower 16 bits of in_val
//    for (i = 0; i < 160; i = i + 1) begin
//      #10 in_val = {16'h0000, input_array[i]}; // Use 16-bit values from the array

//      // Wait for the output to change and log the time for each output
//      wait(out0 !== prev_out0 || out1 !== prev_out1 || out2 !== prev_out2 || out3 !== prev_out3);
      
//      // Log the delay for each output if it changed
//      if (out0 !== prev_out0)
//        $fwrite(delay_log, "Input: %h, Output: out0, Time: %0t ns\n", in_val, $time);
//      if (out1 !== prev_out1)
//        $fwrite(delay_log, "Input: %h, Output: out1, Time: %0t ns\n", in_val, $time);
//      if (out2 !== prev_out2)
//        $fwrite(delay_log, "Input: %h, Output: out2, Time: %0t ns\n", in_val, $time);
//      if (out3 !== prev_out3)
//        $fwrite(delay_log, "Input: %h, Output: out3, Time: %0t ns\n", in_val, $time);

//      // Update previous output values for the next iteration
//      prev_out0 = out0;
//      prev_out1 = out1;
//      prev_out2 = out2;
//      prev_out3 = out3;
//    end

//    // Close the log file
//    $fclose(delay_log);

//    // Finish simulation
//    $finish;
//  end
//endmodule
