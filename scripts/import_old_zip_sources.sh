#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZIP_PATH="${1:-/home/mrunal/Desktop/ISVLSI-Extension-Experiments-20260407T075205Z-3-001.zip}"

RAW_DIR="$ROOT_DIR/raw_zip_import"
IMPL_DIR="$ROOT_DIR/implementations"
REF_DIR="$ROOT_DIR/reference"

if [[ ! -f "$ZIP_PATH" ]]; then
  echo "Zip not found: $ZIP_PATH" >&2
  exit 1
fi

rm -rf "$RAW_DIR" "$IMPL_DIR" "$REF_DIR"
mkdir -p "$RAW_DIR" "$IMPL_DIR"/{aoig,mig,mmig} "$REF_DIR/ascon"

extract_project_files() {
  local project="$1"
  local prefix
  local dest
  local file

  mkdir -p "$RAW_DIR/$project/sources" "$RAW_DIR/$project/sim"

  prefix="ISVLSI-Extension-Experiments/$project/${project}.srcs/sources_1/new/"
  while IFS= read -r file; do
    dest="$RAW_DIR/$project/sources/$(basename "$file")"
    unzip -p "$ZIP_PATH" "$file" > "$dest"
  done < <(unzip -Z1 "$ZIP_PATH" | grep "^$prefix" | grep '\.v$')

  prefix="ISVLSI-Extension-Experiments/$project/${project}.srcs/sim_1/new/"
  while IFS= read -r file; do
    dest="$RAW_DIR/$project/sim/$(basename "$file")"
    unzip -p "$ZIP_PATH" "$file" > "$dest"
  done < <(unzip -Z1 "$ZIP_PATH" | grep "^$prefix" | grep '\.v$')
}

copy_logic_primitives() {
  local dest="$1"
  mkdir -p "$dest"
  cp "$RAW_DIR/Half_Adder_New/sources/AND.v" "$dest/"
  cp "$RAW_DIR/Half_Adder_New/sources/OR.v" "$dest/"
  cp "$RAW_DIR/Half_Adder_New/sources/NOT.v" "$dest/"
  cp "$RAW_DIR/Half_Adder_New/sources/maj.v" "$dest/"
  cp "$RAW_DIR/Half_Adder_New/sources/min.v" "$dest/"
}

write_half_adder() {
  local impl="$1"
  local file="$2"

  case "$impl" in
    aoig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1, op2, an, bn;

  NOT not_gate1(.a(a), .inverted(an));
  NOT not_gate2(.a(b), .inverted(bn));
  AND and_gate1(.a(an), .b(b), .result(op1));
  AND and_gate2(.a(a), .b(bn), .result(op2));
  OR or_gate1(.a(op1), .b(op2), .result(sum));
  AND and_gate3(.a(a), .b(b), .result(carry));
endmodule
EOF
      ;;
    mig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1, comp_carry;

  maj maj_gate1(.a(a), .b(b), .c(1'b0), .result(carry));
  maj maj_gate2(.a(a), .b(b), .c(1'b1), .result(op1));
  NOT not_gate1(.a(carry), .inverted(comp_carry));
  maj maj_gate3(.a(comp_carry), .b(op1), .c(1'b0), .result(sum));
endmodule
EOF
      ;;
    mmig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module HA(
  input wire a,
  input wire b,
  output wire sum,
  output wire carry
);
  wire op1;

  maj maj_gate1(.a(a), .b(b), .c(1'b0), .result(carry));
  min min_gate1(.a(a), .b(b), .c(1'b1), .result(op1));
  min min_gate2(.a(carry), .b(op1), .c(1'b1), .result(sum));
endmodule
EOF
      ;;
  esac
}

write_full_adder() {
  local impl="$1"
  local file="$2"

  case "$impl" in
    aoig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire a_bar, b_bar, cin_bar;
  wire and1, and2, and3, and4, and5, and6, and7, and8, and9, and10, and11, and12, and13;

  NOT not_a(.a(a), .inverted(a_bar));
  NOT not_b(.a(b), .inverted(b_bar));
  NOT not_cin(.a(cin), .inverted(cin_bar));

  AND and_gate1(.a(cin), .b(b), .result(and1));
  NOT not_and1(.a(and1), .inverted(and2));
  AND and_gate3(.a(cin_bar), .b(b_bar), .result(and3));
  NOT not_and3(.a(and3), .inverted(and4));
  AND and_gate5(.a(and2), .b(and4), .result(and5));
  NOT not_and5(.a(and5), .inverted(and6));
  AND and_gate7(.a(and6), .b(a), .result(and7));
  NOT not_and7(.a(and7), .inverted(and8));
  AND and_gate9(.a(and5), .b(a_bar), .result(and9));
  NOT not_and9(.a(and9), .inverted(and10));
  AND and_gate11(.a(and8), .b(and10), .result(and11));
  NOT not_and11(.a(and11), .inverted(sum));

  AND and_gate12(.a(and2), .b(a_bar), .result(and12));
  NOT not_and13(.a(and12), .inverted(and13));
  AND and_gate13(.a(and4), .b(and13), .result(cout));
endmodule
EOF
      ;;
    mig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire op1, comp_a, comp_cout;

  NOT not_gate1(.a(a), .inverted(comp_a));
  maj maj_gate1(.a(a), .b(b), .c(cin), .result(cout));
  maj maj_gate2(.a(comp_a), .b(b), .c(cin), .result(op1));
  NOT not_gate2(.a(cout), .inverted(comp_cout));
  maj maj_gate3(.a(a), .b(op1), .c(comp_cout), .result(sum));
endmodule
EOF
      ;;
    mmig)
      cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module FA(
  input wire a,
  input wire b,
  input wire cin,
  output wire sum,
  output wire cout
);
  wire op1, comp_cin;

  maj maj_gate1(.a(a), .b(b), .c(cin), .result(cout));
  NOT not_gate1(.a(cin), .inverted(comp_cin));
  min min_gate1(.a(a), .b(b), .c(comp_cin), .result(op1));
  min min_gate2(.a(comp_cin), .b(op1), .c(cout), .result(sum));
endmodule
EOF
      ;;
  esac
}

write_xor_bit_aoig() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module xor_aoig(
  input wire x,
  input wire y,
  output wire op
);
  wire xn, yn, t1, t2;

  NOT inv0(.a(x), .inverted(xn));
  NOT inv1(.a(y), .inverted(yn));
  AND and1(.a(xn), .b(y), .result(t1));
  AND and2(.a(x), .b(yn), .result(t2));
  OR or1(.a(t1), .b(t2), .result(op));
endmodule
EOF
}

write_xor_bit_mig() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module xor_mig(
  input wire x,
  input wire y,
  output wire op
);
  wire maj_a, maj_b, xn, yn;

  NOT inv0(.a(x), .inverted(xn));
  NOT inv1(.a(y), .inverted(yn));
  maj maj1(.a(xn), .b(y), .c(1'b0), .result(maj_a));
  maj maj2(.a(x), .b(yn), .c(1'b0), .result(maj_b));
  maj maj3(.a(maj_a), .b(maj_b), .c(1'b1), .result(op));
endmodule
EOF
}

write_xor_bit_mmig() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module xor_mmig(
  input wire x,
  input wire y,
  output wire op
);
  wire min_a, min_b, xn;

  NOT inv0(.a(x), .inverted(xn));
  min min1(.a(x), .b(y), .c(1'b1), .result(min_a));
  min min2(.a(xn), .b(y), .c(1'b0), .result(min_b));
  min min3(.a(min_a), .b(min_b), .c(y), .result(op));
endmodule
EOF
}

write_xor_wrapper() {
  local file="$1"
  local width="$2"
  local bit_module="$3"
  local module_name="$4"
  local i

  {
    echo '`timescale 1ns / 1ps'
    echo
    echo "module $module_name("
    echo "  input wire [$((width - 1)):0] in0,"
    echo "  input wire [$((width - 1)):0] in1,"
    echo "  output wire [$((width - 1)):0] op"
    echo ');'
    echo
    for ((i = 0; i < width; ++i)); do
      echo "  $bit_module x$i(.x(in0[$i]), .y(in1[$i]), .op(op[$i]));"
    done
    echo 'endmodule'
  } > "$file"
}

write_variant_cell() {
  local module_name="$1"
  local file="$2"

  {
    echo '`timescale 1ns / 1ps'
    echo
    echo "module $module_name("
    echo '  input wire A,'
    echo '  input wire B,'
    echo '  input wire Cin,'
    echo '  output wire Sum,'
    echo '  output wire Cout'
    echo ');'
    echo '  wire sum1, c1, c2;'
    echo
    echo '  HA ha1(.a(A), .b(B), .sum(sum1), .carry(c1));'
    echo '  HA ha2(.a(sum1), .b(Cin), .sum(Sum), .carry(c2));'
    echo "  maj maj_gate(.a(c1), .b(c2), .c(1'b1), .result(Cout));"
    echo 'endmodule'
  } > "$file"
}

write_ripple_adder() {
  local file="$1"
  local width="$2"
  local cell_module="$3"
  local output_name="$4"
  local i

  {
    echo '`timescale 1ns / 1ps'
    echo
    echo 'module Adder('
    echo "  input wire [$((width - 1)):0] A,"
    echo "  input wire [$((width - 1)):0] B,"
    echo "  output wire [$((width - 1)):0] $output_name"
    echo ');'
    echo "  wire [$((width - 1)):0] temp_sum;"
    echo "  wire [$((width - 1)):0] temp_cout;"
    echo
    echo "  $cell_module add0(.A(A[0]), .B(B[0]), .Cin(1'b0), .Sum(temp_sum[0]), .Cout(temp_cout[0]));"
    for ((i = 1; i < width; ++i)); do
      echo "  $cell_module add$i(.A(A[$i]), .B(B[$i]), .Cin(temp_cout[$((i - 1))]), .Sum(temp_sum[$i]), .Cout(temp_cout[$i]));"
    done
    echo
    echo "  assign $output_name = temp_sum;"
    echo 'endmodule'
  } > "$file"
}

write_marx2_top() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module marx2(
  input [31:0] in,
  output [7:0] out0,
  output [7:0] out1,
  output [7:0] out2,
  output [7:0] out3
);
  wire [7:0] in0, in1, in2, in3;
  wire [7:0] s_in0, s_in1, s_in2, s_in3;
  wire [7:0] t_in3, t_in2, t_in1, t_in0;

  assign in3 = in[31:24];
  assign in2 = in[23:16];
  assign in1 = in[15:8];
  assign in0 = in[7:0];

  assign s_in3 = {in3[6:0], in3[7]};
  assign s_in2 = {in2[5:0], in2[7:6]};
  assign s_in1 = {in1[0], in1[7:1]};
  assign s_in0 = {in0[4:0], in0[7:5]};

  Adder add_stage3(.A(s_in3), .B(in2), .out(t_in3));
  XOR8 xor0(.in0(s_in2), .in1(t_in3), .op(t_in2));
  Adder add_stage1(.A(s_in1), .B(in0), .out(t_in1));
  XOR8 xor1(.in0(s_in0), .in1(t_in1), .op(t_in0));

  assign out0 = t_in0;
  assign out1 = t_in1;
  assign out2 = t_in2;
  assign out3 = t_in3;
endmodule
EOF
}

write_speckey_top() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module speckey(
  input [31:0] in,
  output [15:0] out_right,
  output [15:0] out_left
);
  wire [15:0] left, right;
  wire [15:0] t_left, t_left2, t_right, t_right2;

  assign left = in[31:16];
  assign right = in[15:0];
  assign t_left = {left[6:0], left[15:7]};
  assign t_right = {right[13:0], right[15:14]};

  Adder add16_1(.A(t_left), .B(right), .out(t_left2));
  XOR16 xor16_1(.in0(t_left2), .in1(t_right), .op(t_right2));

  assign out_left = t_left2;
  assign out_right = t_right2;
endmodule
EOF
}

write_speck_top() {
  local file="$1"
  cat > "$file" <<'EOF'
`timescale 1ns / 1ps

module SPECK(
  input [31:0] in,
  output [15:0] left,
  output [15:0] right,
  output [15:0] debug_key
);
  wire [15:0] left_part, right_part, k;
  wire [15:0] r_left, t_left, r_right, s_right, s_left;

  assign k = 16'hFAF5;
  assign left_part = in[31:16];
  assign right_part = in[15:0];
  assign r_right = {right_part[13:0], right_part[15:14]};
  assign r_left = {left_part[6:0], left_part[15:7]};

  Adder add1(.A(r_left), .B(right_part), .out(s_left));
  XOR16 xor1(.in0(s_left), .in1(k), .op(t_left));
  XOR16 xor2(.in0(t_left), .in1(r_right), .op(s_right));

  assign left = t_left;
  assign right = s_right;
  assign debug_key = k;
endmodule
EOF
}

populate_half_adder_impl() {
  local impl="$1"
  local dest="$IMPL_DIR/$impl/half_adder"
  copy_logic_primitives "$dest"
  write_half_adder "$impl" "$dest/HA.v"
}

populate_full_adder_impl() {
  local impl="$1"
  local dest="$IMPL_DIR/$impl/full_adder"
  copy_logic_primitives "$dest"
  write_full_adder "$impl" "$dest/FA.v"
}

populate_marx2_impl() {
  local impl="$1"
  local dest="$IMPL_DIR/$impl/marx2"
  local cell_module
  local bit_module

  copy_logic_primitives "$dest"
  write_half_adder "$impl" "$dest/HA.v"
  write_marx2_top "$dest/marx2.v"

  case "$impl" in
    aoig)
      cell_module="AOIG_Adder"
      bit_module="xor_aoig"
      write_variant_cell "$cell_module" "$dest/AOIG_Adder.v"
      write_xor_bit_aoig "$dest/xor_aoig.v"
      ;;
    mig)
      cell_module="MIG_Adder"
      bit_module="xor_mig"
      write_variant_cell "$cell_module" "$dest/MIG_Adder.v"
      write_xor_bit_mig "$dest/xor_mig.v"
      ;;
    mmig)
      cell_module="mMIG_Adder"
      bit_module="xor_mmig"
      write_variant_cell "$cell_module" "$dest/mMIG_Adder.v"
      write_xor_bit_mmig "$dest/xor_mmig.v"
      ;;
  esac

  write_ripple_adder "$dest/Adder.v" 8 "$cell_module" "out"
  write_xor_wrapper "$dest/XOR8.v" 8 "$bit_module" "XOR8"
}

populate_speckey_impl() {
  local impl="$1"
  local dest="$IMPL_DIR/$impl/speckey"
  local cell_module
  local bit_module

  copy_logic_primitives "$dest"
  write_half_adder "$impl" "$dest/HA.v"
  write_speckey_top "$dest/speckey.v"

  case "$impl" in
    aoig)
      cell_module="AOIG_Adder"
      bit_module="xor_aoig"
      write_variant_cell "$cell_module" "$dest/AOIG_Adder.v"
      write_xor_bit_aoig "$dest/xor_aoig.v"
      ;;
    mig)
      cell_module="MIG_Adder"
      bit_module="xor_mig"
      write_variant_cell "$cell_module" "$dest/MIG_Adder.v"
      write_xor_bit_mig "$dest/xor_mig.v"
      ;;
    mmig)
      cell_module="mMIG_Adder"
      bit_module="xor_mmig"
      write_variant_cell "$cell_module" "$dest/mMIG_Adder.v"
      write_xor_bit_mmig "$dest/xor_mmig.v"
      ;;
  esac

  write_ripple_adder "$dest/Adder.v" 16 "$cell_module" "out"
  write_xor_wrapper "$dest/XOR16.v" 16 "$bit_module" "XOR16"
}

populate_speck_impl() {
  local impl="$1"
  local dest="$IMPL_DIR/$impl/speck"
  local cell_module
  local bit_module

  copy_logic_primitives "$dest"
  write_half_adder "$impl" "$dest/HA.v"
  write_speck_top "$dest/SPECK.v"

  case "$impl" in
    aoig)
      cell_module="AOIG_Adder"
      bit_module="xor_aoig"
      write_variant_cell "$cell_module" "$dest/AOIG_Adder.v"
      write_xor_bit_aoig "$dest/xor_aoig.v"
      ;;
    mig)
      cell_module="MIG_Adder"
      bit_module="xor_mig"
      write_variant_cell "$cell_module" "$dest/MIG_Adder.v"
      write_xor_bit_mig "$dest/xor_mig.v"
      ;;
    mmig)
      cell_module="mMIG_Adder"
      bit_module="xor_mmig"
      write_variant_cell "$cell_module" "$dest/mMIG_Adder.v"
      write_xor_bit_mmig "$dest/xor_mmig.v"
      ;;
  esac

  write_ripple_adder "$dest/Adder.v" 16 "$cell_module" "out"
  write_xor_wrapper "$dest/XOR16.v" 16 "$bit_module" "XOR16"
}

extract_project_files "Half_Adder_New"
extract_project_files "Full_Adder_New"
extract_project_files "marx2"
extract_project_files "speckey"
extract_project_files "SPECK"

for impl in aoig mig mmig; do
  populate_half_adder_impl "$impl"
  populate_full_adder_impl "$impl"
  populate_marx2_impl "$impl"
  populate_speckey_impl "$impl"
  populate_speck_impl "$impl"
done

cp "$RAW_DIR/SPECK/sources/ASCON.v" "$REF_DIR/ascon/"

cat > "$ROOT_DIR/import_layout.txt" <<'EOF'
raw_zip_import/
  Exact HDL and simulation files extracted from the zip, grouped by original Vivado project.

implementations/
  aoig/
  mig/
  mmig/
    Each implementation folder contains normalized benchmark-specific HDL so the variants are easier to read.

reference/
  ascon/
    Imported as a reference block because it was present in the zip but not split into AOIG/MIG/mMIG variants.
EOF

echo "Imported sources into:"
echo "  $RAW_DIR"
echo "  $IMPL_DIR"
echo "  $REF_DIR"
