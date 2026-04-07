#!/usr/bin/env python3
from __future__ import annotations

import csv
import math
import shutil
import textwrap
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, Iterable, List, Sequence


ROOT = Path(__file__).resolve().parent.parent
SUITE_ROOT = ROOT / "generated" / "extension_suite"
IMPLEMENTATIONS = ("aoig", "mig", "mmig")
COMMON_HEADER = "`timescale 1ns / 1ps\n\n"


@dataclass(frozen=True)
class BenchmarkSpec:
    name: str
    family: str
    description: str
    top: str = "top"


BENCHMARK_SPECS: Sequence[BenchmarkSpec] = (
    BenchmarkSpec("rca_08", "adder_family", "8-bit ripple-carry adder"),
    BenchmarkSpec("rca_16", "adder_family", "16-bit ripple-carry adder"),
    BenchmarkSpec("rca_24", "adder_family", "24-bit ripple-carry adder"),
    BenchmarkSpec("rca_32", "adder_family", "32-bit ripple-carry adder"),
    BenchmarkSpec("rca_48", "adder_family", "48-bit ripple-carry adder"),
    BenchmarkSpec("rca_64", "adder_family", "64-bit ripple-carry adder"),
    BenchmarkSpec("adder_subtractor_16", "adder_family", "16-bit adder-subtractor"),
    BenchmarkSpec("accumulator_16", "adder_family", "16-bit combinational accumulator stage"),
    BenchmarkSpec("csa_tree_16", "adder_family", "16-bit carry-save reduction tree"),
    BenchmarkSpec("carry_select_16", "secondary_adders", "16-bit carry-select adder"),
    BenchmarkSpec("carry_skip_16", "secondary_adders", "16-bit carry-skip adder"),
    BenchmarkSpec("cla_16", "secondary_adders", "16-bit carry-lookahead adder"),
    BenchmarkSpec("array_multiplier_8", "multiplier_family", "8x8 array multiplier"),
    BenchmarkSpec("array_multiplier_16", "multiplier_family", "16x16 array multiplier"),
    BenchmarkSpec("array_multiplier_24", "multiplier_family", "24x24 array multiplier"),
    BenchmarkSpec("wallace_multiplier_16", "multiplier_family", "16x16 Wallace-style multiplier"),
    BenchmarkSpec("mac_8", "dsp_family", "8-bit multiply-accumulate datapath"),
    BenchmarkSpec("mac_16", "dsp_family", "16-bit multiply-accumulate datapath"),
    BenchmarkSpec("popcount_32", "dsp_family", "32-bit population count"),
    BenchmarkSpec("alu_8", "alu_family", "8-bit ALU"),
    BenchmarkSpec("alu_16", "alu_family", "16-bit ALU"),
    BenchmarkSpec("comparator_16", "alu_family", "16-bit comparator"),
    BenchmarkSpec("minmax_16", "alu_family", "16-bit min/max selector"),
    BenchmarkSpec("marx2", "crypto_family", "MARX-2 S-box"),
    BenchmarkSpec("speckey", "crypto_family", "SPECKEY block"),
    BenchmarkSpec("speck", "crypto_family", "SPECK round"),
    BenchmarkSpec("ascon_sbox", "crypto_family", "ASCON 5-bit S-box"),
    BenchmarkSpec("chacha_qr_32", "crypto_family", "ChaCha quarter round"),
)


def load_text(path: Path) -> str:
    return path.read_text()


def write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    normalized = text.rstrip() + "\n"
    path.write_text(normalized)


def verilog_module(name: str, ports: str, body: Iterable[str], keep_hierarchy: bool = True) -> str:
    lines = [COMMON_HEADER]
    if keep_hierarchy:
        lines.append('(* keep_hierarchy = "yes" *)\n')
    lines.append(f"module {name}(\n{ports}\n);\n")
    for line in body:
        lines.append(f"{line}\n")
    lines.append("endmodule\n")
    return "".join(lines)


def copy_common_cells(implementation: str, dst_dir: Path) -> None:
    base_half = ROOT / "implementations" / implementation / "half_adder"
    base_full = ROOT / "implementations" / implementation / "full_adder"

    for cell_name in ("AND.v", "OR.v", "NOT.v", "maj.v", "min.v"):
        shutil.copy2(base_half / cell_name, dst_dir / cell_name)

    shutil.copy2(base_half / "HA.v", dst_dir / "HA.v")
    shutil.copy2(base_full / "FA.v", dst_dir / "FA.v")
    write_text(dst_dir / "XOR_CELL.v", emit_xor2_module(implementation))


def emit_xor2_module(implementation: str) -> str:
    if implementation == "aoig":
        body = [
            "  wire xn, yn, t1, t2;",
            "",
            "  NOT inv0(.a(x), .inverted(xn));",
            "  NOT inv1(.a(y), .inverted(yn));",
            "  AND and0(.a(xn), .b(y), .result(t1));",
            "  AND and1(.a(x), .b(yn), .result(t2));",
            "  OR or0(.a(t1), .b(t2), .result(op));",
        ]
    elif implementation == "mig":
        body = [
            "  wire maj_a, maj_b, xn, yn;",
            "",
            "  NOT inv0(.a(x), .inverted(xn));",
            "  NOT inv1(.a(y), .inverted(yn));",
            "  maj maj0(.a(xn), .b(y), .c(1'b0), .result(maj_a));",
            "  maj maj1(.a(x), .b(yn), .c(1'b0), .result(maj_b));",
            "  maj maj2(.a(maj_a), .b(maj_b), .c(1'b1), .result(op));",
        ]
    else:
        body = [
            "  wire min_a, min_b, xn;",
            "",
            "  NOT inv0(.a(x), .inverted(xn));",
            "  min min0(.a(x), .b(y), .c(1'b1), .result(min_a));",
            "  min min1(.a(xn), .b(y), .c(1'b0), .result(min_b));",
            "  min min2(.a(min_a), .b(min_b), .c(y), .result(op));",
        ]
    ports = "  input wire x,\n  input wire y,\n  output wire op"
    return verilog_module("XOR_CELL", ports, body)


def emit_rca_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire cin,\n"
        f"  output wire [{width - 1}:0] sum,\n"
        "  output wire cout"
    )
    body = [f"  wire [{width}:0] c;", "", "  assign c[0] = cin;", f"  assign cout = c[{width}];", ""]
    for bit in range(width):
        body.append(
            f"  FA fa_{bit}(.a(a[{bit}]), .b(b[{bit}]), .cin(c[{bit}]), .sum(sum[{bit}]), .cout(c[{bit + 1}]));"
        )
    return verilog_module(module_name, ports, body)


def emit_xor_bus_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{width - 1}:0] y"
    )
    body = []
    for bit in range(width):
        body.append(f"  XOR_CELL xor_{bit}(.x(a[{bit}]), .y(b[{bit}]), .op(y[{bit}]));")
    return verilog_module(module_name, ports, body)


def emit_cskip4_module() -> str:
    ports = (
        "  input wire [3:0] a,\n"
        "  input wire [3:0] b,\n"
        "  input wire cin,\n"
        "  output wire [3:0] sum,\n"
        "  output wire cout"
    )
    body = [
        "  wire [3:0] p;",
        "  wire ripple_cout;",
        "  wire propagate;",
        "  wire p01;",
        "  wire p012;",
        "",
        "  XOR_CELL xor0(.x(a[0]), .y(b[0]), .op(p[0]));",
        "  XOR_CELL xor1(.x(a[1]), .y(b[1]), .op(p[1]));",
        "  XOR_CELL xor2(.x(a[2]), .y(b[2]), .op(p[2]));",
        "  XOR_CELL xor3(.x(a[3]), .y(b[3]), .op(p[3]));",
        "  RCA_4 ripple(.a(a), .b(b), .cin(cin), .sum(sum), .cout(ripple_cout));",
        "  AND and0(.a(p[0]), .b(p[1]), .result(p01));",
        "  AND and1(.a(p01), .b(p[2]), .result(p012));",
        "  AND and2(.a(p012), .b(p[3]), .result(propagate));",
        "  assign cout = propagate ? cin : ripple_cout;",
    ]
    return verilog_module("CSKIP4", ports, body)


def emit_cla4_module() -> str:
    ports = (
        "  input wire [3:0] a,\n"
        "  input wire [3:0] b,\n"
        "  input wire cin,\n"
        "  output wire [3:0] sum,\n"
        "  output wire cout"
    )
    body = [
        "  wire [3:0] p;",
        "  wire [3:0] g;",
        "  wire c1, c2, c3, c4;",
        "",
        "  XOR_CELL xor0(.x(a[0]), .y(b[0]), .op(p[0]));",
        "  XOR_CELL xor1(.x(a[1]), .y(b[1]), .op(p[1]));",
        "  XOR_CELL xor2(.x(a[2]), .y(b[2]), .op(p[2]));",
        "  XOR_CELL xor3(.x(a[3]), .y(b[3]), .op(p[3]));",
        "  AND and0(.a(a[0]), .b(b[0]), .result(g[0]));",
        "  AND and1(.a(a[1]), .b(b[1]), .result(g[1]));",
        "  AND and2(.a(a[2]), .b(b[2]), .result(g[2]));",
        "  AND and3(.a(a[3]), .b(b[3]), .result(g[3]));",
        "  assign c1 = g[0] | (p[0] & cin);",
        "  assign c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);",
        "  assign c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);",
        "  assign c4 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & cin);",
        "  XOR_CELL sum0(.x(p[0]), .y(cin), .op(sum[0]));",
        "  XOR_CELL sum1(.x(p[1]), .y(c1), .op(sum[1]));",
        "  XOR_CELL sum2(.x(p[2]), .y(c2), .op(sum[2]));",
        "  XOR_CELL sum3(.x(p[3]), .y(c3), .op(sum[3]));",
        "  assign cout = c4;",
    ]
    return verilog_module("CLA4", ports, body)


def emit_comparator_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  output wire eq,\n"
        "  output wire lt,\n"
        "  output wire gt"
    )
    body = [
        f"  wire [{width - 1}:0] b_inv;",
        f"  wire [{width - 1}:0] diff;",
        f"  wire [{width - 1}:0] neq_bits;",
        "  wire cout;",
        "  wire neq_any;",
        "",
    ]
    for bit in range(width):
        body.append(f"  NOT inv_b_{bit}(.a(b[{bit}]), .inverted(b_inv[{bit}]));")
    body.append(f"  RCA_{width} sub_cmp(.a(a), .b(b_inv), .cin(1'b1), .sum(diff), .cout(cout));")
    for bit in range(width):
        body.append(f"  XOR_CELL neq_{bit}(.x(a[{bit}]), .y(b[{bit}]), .op(neq_bits[{bit}]));")
    body.extend(
        [
            "  assign neq_any = |neq_bits;",
            "  assign eq = ~neq_any;",
            "  assign lt = ~cout;",
            "  assign gt = (~lt) & (~eq);",
        ]
    )
    return verilog_module(module_name, ports, body)


def emit_array_multiplier_module(module_name: str, width: int) -> str:
    out_width = width * 2
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{out_width - 1}:0] product"
    )
    body: List[str] = []
    for row in range(width):
        for col in range(width):
            body.append(f"  wire pp_{row}_{col};")
    body.append("")
    for row in range(width):
        body.append(f"  wire [{out_width - 1}:0] row_{row};")
    body.append("")
    for row in range(width):
        for col in range(width):
            body.append(f"  AND and_pp_{row}_{col}(.a(a[{col}]), .b(b[{row}]), .result(pp_{row}_{col}));")
    body.append("")
    for row in range(width):
        row_bits: List[str] = []
        for bit in range(out_width - 1, -1, -1):
            src_idx = bit - row
            if 0 <= src_idx < width:
                row_bits.append(f"pp_{row}_{src_idx}")
            else:
                row_bits.append("1'b0")
        body.append(f"  assign row_{row} = {{{', '.join(row_bits)}}};")
    body.append("")
    body.append(f"  wire [{out_width - 1}:0] acc_0;")
    body.append("  assign acc_0 = row_0;")
    body.append("")
    for row in range(1, width):
        body.append(f"  wire [{out_width - 1}:0] acc_{row};")
        body.append(f"  wire carry_{row};")
        body.append(
            f"  RCA_{out_width} add_row_{row}(.a(acc_{row - 1}), .b(row_{row}), .cin(1'b0), .sum(acc_{row}), .cout(carry_{row}));"
        )
        body.append("")
    body.append(f"  assign product = acc_{width - 1};")
    return verilog_module(module_name, ports, body)


def emit_wallace_multiplier_module(module_name: str, width: int) -> str:
    out_width = width * 2
    final_width = out_width + 1
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{out_width - 1}:0] product"
    )
    body: List[str] = []
    columns: Dict[int, List[str]] = {}

    for row in range(width):
        for col in range(width):
            sig = f"pp_{row}_{col}"
            body.append(f"  wire {sig};")
            columns.setdefault(row + col, []).append(sig)
    body.append("")

    for row in range(width):
        for col in range(width):
            body.append(f"  AND and_pp_{row}_{col}(.a(a[{col}]), .b(b[{row}]), .result(pp_{row}_{col}));")

    compress_idx = 0
    max_col = out_width - 1
    while any(len(columns.get(col, [])) > 2 for col in range(max_col + 1)):
        for col in range(max_col + 1):
            while len(columns.get(col, [])) > 2:
                a_sig = columns[col].pop(0)
                b_sig = columns[col].pop(0)
                c_sig = columns[col].pop(0)
                sum_sig = f"ws_{compress_idx}"
                carry_sig = f"wc_{compress_idx}"
                body.append(f"  wire {sum_sig};")
                body.append(f"  wire {carry_sig};")
                body.append(
                    f"  FA wallace_fa_{compress_idx}(.a({a_sig}), .b({b_sig}), .cin({c_sig}), .sum({sum_sig}), .cout({carry_sig}));"
                )
                columns.setdefault(col, []).append(sum_sig)
                columns.setdefault(col + 1, []).append(carry_sig)
                compress_idx += 1
        max_col += 1

    body.append("")
    body.append(f"  wire [{final_width - 1}:0] op_a;")
    body.append(f"  wire [{final_width - 1}:0] op_b;")
    body.append(f"  wire [{final_width - 1}:0] final_sum;")
    body.append("  wire final_cout;")
    op_a_bits: List[str] = []
    op_b_bits: List[str] = []
    for col in range(final_width - 1, -1, -1):
        bits = columns.get(col, [])
        op_a_bits.append(bits[0] if len(bits) > 0 else "1'b0")
        op_b_bits.append(bits[1] if len(bits) > 1 else "1'b0")
    body.append(f"  assign op_a = {{{', '.join(op_a_bits)}}};")
    body.append(f"  assign op_b = {{{', '.join(op_b_bits)}}};")
    body.append(f"  RCA_{final_width} wallace_final(.a(op_a), .b(op_b), .cin(1'b0), .sum(final_sum), .cout(final_cout));")
    body.append(f"  assign product = final_sum[{out_width - 1}:0];")
    return verilog_module(module_name, ports, body)


def emit_popcount_module(module_name: str, width: int) -> str:
    result_width = math.ceil(math.log2(width + 1))
    ports = (
        f"  input wire [{width - 1}:0] in,\n"
        f"  output wire [{result_width - 1}:0] count"
    )
    body: List[str] = []
    operands: List[str] = []
    for idx in range(width):
        name = f"op_init_{idx}"
        body.append(f"  wire [{result_width - 1}:0] {name};")
        upper_zeros = result_width - 1
        if upper_zeros > 0:
            body.append(f"  assign {name} = {{{upper_zeros}'b0, in[{idx}]}};")
        else:
            body.append(f"  assign {name} = in[{idx}];")
        operands.append(name)
    body.append("")

    stage = 0
    while len(operands) > 1:
        next_operands: List[str] = []
        for idx in range(0, len(operands), 2):
            if idx + 1 >= len(operands):
                next_operands.append(operands[idx])
                continue
            sum_name = f"stage_{stage}_sum_{idx // 2}"
            carry_name = f"stage_{stage}_carry_{idx // 2}"
            body.append(f"  wire [{result_width - 1}:0] {sum_name};")
            body.append(f"  wire {carry_name};")
            body.append(
                f"  RCA_{result_width} pop_add_{stage}_{idx // 2}(.a({operands[idx]}), .b({operands[idx + 1]}), .cin(1'b0), .sum({sum_name}), .cout({carry_name}));"
            )
            next_operands.append(sum_name)
        body.append("")
        operands = next_operands
        stage += 1

    body.append(f"  assign count = {operands[0]};")
    return verilog_module(module_name, ports, body)


def emit_minmax_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{width - 1}:0] min_out,\n"
        f"  output wire [{width - 1}:0] max_out"
    )
    body = [
        "  wire eq;",
        "  wire lt;",
        "  wire gt;",
        "",
        f"  CMP_{width} cmp_inst(.a(a), .b(b), .eq(eq), .lt(lt), .gt(gt));",
        "  assign min_out = lt ? a : b;",
        "  assign max_out = lt ? b : a;",
    ]
    return verilog_module(module_name, ports, body)


def emit_alu_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire [2:0] op,\n"
        f"  output wire [{width - 1}:0] result,\n"
        "  output wire carry_out,\n"
        "  output wire eq,\n"
        "  output wire lt"
    )
    body = [
        f"  wire [{width - 1}:0] add_res;",
        f"  wire [{width - 1}:0] sub_res;",
        f"  wire [{width - 1}:0] xor_res;",
        f"  wire [{width - 1}:0] shift_res;",
        f"  wire [{width - 1}:0] cmp_eq_bus;",
        f"  wire [{width - 1}:0] cmp_lt_bus;",
        "  wire add_cout;",
        "  wire sub_cout;",
        "  wire gt;",
        "",
        f"  RCA_{width} alu_add(.a(a), .b(b), .cin(1'b0), .sum(add_res), .cout(add_cout));",
        f"  ADD_SUB_{width} alu_sub(.a(a), .b(b), .sub(1'b1), .result(sub_res), .cout(sub_cout));",
        f"  XOR_BUS_{width} alu_xor(.a(a), .b(b), .y(xor_res));",
        f"  CMP_{width} alu_cmp(.a(a), .b(b), .eq(eq), .lt(lt), .gt(gt));",
        f"  assign shift_res = {{{width - 1}'b0, 1'b0}} | (a << 1);",
        f"  assign cmp_eq_bus = {{{width - 1}'b0, eq}};",
        f"  assign cmp_lt_bus = {{{width - 1}'b0, lt}};",
        "  assign result = (op == 3'b000) ? add_res :",
        "                  (op == 3'b001) ? sub_res :",
        "                  (op == 3'b010) ? xor_res :",
        "                  (op == 3'b011) ? (a & b) :",
        "                  (op == 3'b100) ? (a | b) :",
        "                  (op == 3'b101) ? cmp_eq_bus :",
        "                  (op == 3'b110) ? cmp_lt_bus :",
        "                  shift_res;",
        "  assign carry_out = (op == 3'b001) ? sub_cout : add_cout;",
    ]
    return verilog_module(module_name, ports, body)


def emit_addsub_module(module_name: str, width: int) -> str:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire sub,\n"
        f"  output wire [{width - 1}:0] result,\n"
        "  output wire cout"
    )
    body = [f"  wire [{width - 1}:0] b_xor;", ""]
    for bit in range(width):
        body.append(f"  XOR_CELL xb_{bit}(.x(b[{bit}]), .y(sub), .op(b_xor[{bit}]));")
    body.append("")
    body.append(f"  RCA_{width} addsub_core(.a(a), .b(b_xor), .cin(sub), .sum(result), .cout(cout));")
    return verilog_module(module_name, ports, body)


def build_rca_benchmark(width: int) -> Dict[str, str]:
    module_name = f"RCA_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire cin,\n"
        f"  output wire [{width - 1}:0] sum,\n"
        "  output wire cout"
    )
    body = [f"  {module_name} dut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));"]
    return {
        f"{module_name}.v": emit_rca_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_adder_subtractor_benchmark(width: int) -> Dict[str, str]:
    module_name = f"ADD_SUB_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire sub,\n"
        f"  output wire [{width - 1}:0] result,\n"
        "  output wire cout"
    )
    body = [f"  {module_name} dut(.a(a), .b(b), .sub(sub), .result(result), .cout(cout));"]
    return {
        f"RCA_{width}.v": emit_rca_module(f"RCA_{width}", width),
        f"{module_name}.v": emit_addsub_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_accumulator_benchmark(width: int) -> Dict[str, str]:
    module_name = f"RCA_{width}"
    ports = (
        f"  input wire [{width - 1}:0] acc_in,\n"
        f"  input wire [{width - 1}:0] data_in,\n"
        f"  output wire [{width - 1}:0] acc_out,\n"
        "  output wire carry_out"
    )
    body = [f"  {module_name} dut(.a(acc_in), .b(data_in), .cin(1'b0), .sum(acc_out), .cout(carry_out));"]
    return {
        f"{module_name}.v": emit_rca_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_csa_tree_benchmark(width: int) -> Dict[str, str]:
    final_width = width + 1
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  input wire [{width - 1}:0] c,\n"
        f"  input wire [{width - 1}:0] d,\n"
        f"  output wire [{width + 1}:0] sum_out"
    )
    body: List[str] = [
        f"  wire [{width - 1}:0] s1;",
        f"  wire [{width - 1}:0] s2;",
        f"  wire [{width}:0] c1;",
        f"  wire [{width}:0] c2;",
        f"  wire [{final_width - 1}:0] final_a;",
        f"  wire [{final_width - 1}:0] final_b;",
        f"  wire [{final_width - 1}:0] final_sum;",
        "  wire final_cout;",
        "",
        "  assign c1[0] = 1'b0;",
        "  assign c2[0] = 1'b0;",
        "",
    ]
    for bit in range(width):
        body.append(
            f"  FA csa1_{bit}(.a(a[{bit}]), .b(b[{bit}]), .cin(c[{bit}]), .sum(s1[{bit}]), .cout(c1[{bit + 1}]));"
        )
    body.append("")
    for bit in range(width):
        body.append(
            f"  FA csa2_{bit}(.a(s1[{bit}]), .b(d[{bit}]), .cin(c1[{bit}]), .sum(s2[{bit}]), .cout(c2[{bit + 1}]));"
        )
    body.extend(
        [
            "",
            f"  assign final_a = {{1'b0, s2}};",
            "  assign final_b = c2;",
            f"  RCA_{final_width} final_add(.a(final_a), .b(final_b), .cin(1'b0), .sum(final_sum), .cout(final_cout));",
            "  assign sum_out = {final_cout, final_sum};",
        ]
    )
    return {
        f"RCA_{final_width}.v": emit_rca_module(f"RCA_{final_width}", final_width),
        "top.v": verilog_module("top", ports, body),
    }


def build_array_multiplier_benchmark(width: int) -> Dict[str, str]:
    out_width = width * 2
    core_name = f"ARRAY_MUL_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{out_width - 1}:0] product"
    )
    body = [f"  {core_name} dut(.a(a), .b(b), .product(product));"]
    return {
        f"RCA_{out_width}.v": emit_rca_module(f"RCA_{out_width}", out_width),
        f"{core_name}.v": emit_array_multiplier_module(core_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_wallace_multiplier_benchmark(width: int) -> Dict[str, str]:
    out_width = width * 2
    final_width = out_width + 1
    core_name = f"WALLACE_MUL_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{out_width - 1}:0] product"
    )
    body = [f"  {core_name} dut(.a(a), .b(b), .product(product));"]
    return {
        f"RCA_{final_width}.v": emit_rca_module(f"RCA_{final_width}", final_width),
        f"{core_name}.v": emit_wallace_multiplier_module(core_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_mac_benchmark(width: int) -> Dict[str, str]:
    mul_width = width * 2
    out_width = mul_width + 1
    mul_name = f"ARRAY_MUL_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  input wire [{mul_width - 1}:0] acc,\n"
        f"  output wire [{out_width - 1}:0] mac_out"
    )
    body = [
        f"  wire [{mul_width - 1}:0] product;",
        f"  wire [{out_width - 1}:0] product_ext;",
        f"  wire [{out_width - 1}:0] acc_ext;",
        "  wire carry_out;",
        "",
        f"  {mul_name} mul_core(.a(a), .b(b), .product(product));",
        "  assign product_ext = {1'b0, product};",
        "  assign acc_ext = {1'b0, acc};",
        f"  RCA_{out_width} acc_add(.a(product_ext), .b(acc_ext), .cin(1'b0), .sum(mac_out), .cout(carry_out));",
    ]
    return {
        f"RCA_{mul_width}.v": emit_rca_module(f"RCA_{mul_width}", mul_width),
        f"RCA_{out_width}.v": emit_rca_module(f"RCA_{out_width}", out_width),
        f"{mul_name}.v": emit_array_multiplier_module(mul_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_popcount_benchmark(width: int) -> Dict[str, str]:
    result_width = math.ceil(math.log2(width + 1))
    module_name = f"POPCOUNT_{width}"
    ports = (
        f"  input wire [{width - 1}:0] in,\n"
        f"  output wire [{result_width - 1}:0] count"
    )
    body = [f"  {module_name} dut(.in(in), .count(count));"]
    return {
        f"RCA_{result_width}.v": emit_rca_module(f"RCA_{result_width}", result_width),
        f"{module_name}.v": emit_popcount_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_carry_select_benchmark(width: int, block: int) -> Dict[str, str]:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire cin,\n"
        f"  output wire [{width - 1}:0] sum,\n"
        "  output wire cout"
    )
    body: List[str] = []
    num_blocks = width // block
    carry_names: List[str] = ["cin"]
    body.append("  wire c_block_0;")
    body.append(f"  RCA_{block} blk0(.a(a[{block - 1}:0]), .b(b[{block - 1}:0]), .cin(cin), .sum(sum[{block - 1}:0]), .cout(c_block_0));")
    carry_names.append("c_block_0")
    for blk in range(1, num_blocks):
        lo = blk * block
        hi = lo + block - 1
        body.extend(
            [
                f"  wire [{block - 1}:0] sum_{blk}_c0;",
                f"  wire [{block - 1}:0] sum_{blk}_c1;",
                f"  wire cout_{blk}_c0;",
                f"  wire cout_{blk}_c1;",
                f"  RCA_{block} blk{blk}_c0(.a(a[{hi}:{lo}]), .b(b[{hi}:{lo}]), .cin(1'b0), .sum(sum_{blk}_c0), .cout(cout_{blk}_c0));",
                f"  RCA_{block} blk{blk}_c1(.a(a[{hi}:{lo}]), .b(b[{hi}:{lo}]), .cin(1'b1), .sum(sum_{blk}_c1), .cout(cout_{blk}_c1));",
                f"  assign sum[{hi}:{lo}] = {carry_names[blk]} ? sum_{blk}_c1 : sum_{blk}_c0;",
                f"  wire c_block_{blk};",
                f"  assign c_block_{blk} = {carry_names[blk]} ? cout_{blk}_c1 : cout_{blk}_c0;",
            ]
        )
        carry_names.append(f"c_block_{blk}")
    body.append(f"  assign cout = {carry_names[-1]};")
    return {
        f"RCA_{block}.v": emit_rca_module(f"RCA_{block}", block),
        "top.v": verilog_module("top", ports, body),
    }


def build_carry_skip_benchmark(width: int, block: int) -> Dict[str, str]:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire cin,\n"
        f"  output wire [{width - 1}:0] sum,\n"
        "  output wire cout"
    )
    body: List[str] = []
    num_blocks = width // block
    carry_in = "cin"
    for blk in range(num_blocks):
        lo = blk * block
        hi = lo + block - 1
        carry_out = "cout" if blk == num_blocks - 1 else f"c_block_{blk}"
        if blk != num_blocks - 1:
            body.append(f"  wire {carry_out};")
        body.append(
            f"  CSKIP4 blk{blk}(.a(a[{hi}:{lo}]), .b(b[{hi}:{lo}]), .cin({carry_in}), .sum(sum[{hi}:{lo}]), .cout({carry_out}));"
        )
        carry_in = carry_out
    return {
        "RCA_4.v": emit_rca_module("RCA_4", 4),
        "CSKIP4.v": emit_cskip4_module(),
        "top.v": verilog_module("top", ports, body),
    }


def build_cla_benchmark(width: int) -> Dict[str, str]:
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire cin,\n"
        f"  output wire [{width - 1}:0] sum,\n"
        "  output wire cout"
    )
    body = [
        "  wire c4;",
        "  wire c8;",
        "  wire c12;",
        "",
        "  CLA4 blk0(.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum[3:0]), .cout(c4));",
        "  CLA4 blk1(.a(a[7:4]), .b(b[7:4]), .cin(c4), .sum(sum[7:4]), .cout(c8));",
        "  CLA4 blk2(.a(a[11:8]), .b(b[11:8]), .cin(c8), .sum(sum[11:8]), .cout(c12));",
        "  CLA4 blk3(.a(a[15:12]), .b(b[15:12]), .cin(c12), .sum(sum[15:12]), .cout(cout));",
    ]
    return {
        "CLA4.v": emit_cla4_module(),
        "top.v": verilog_module("top", ports, body),
    }


def build_comparator_benchmark(width: int) -> Dict[str, str]:
    module_name = f"CMP_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  output wire eq,\n"
        "  output wire lt,\n"
        "  output wire gt"
    )
    body = [f"  {module_name} dut(.a(a), .b(b), .eq(eq), .lt(lt), .gt(gt));"]
    return {
        f"RCA_{width}.v": emit_rca_module(f"RCA_{width}", width),
        f"{module_name}.v": emit_comparator_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_minmax_benchmark(width: int) -> Dict[str, str]:
    module_name = f"MINMAX_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        f"  output wire [{width - 1}:0] min_out,\n"
        f"  output wire [{width - 1}:0] max_out"
    )
    body = [f"  {module_name} dut(.a(a), .b(b), .min_out(min_out), .max_out(max_out));"]
    return {
        f"RCA_{width}.v": emit_rca_module(f"RCA_{width}", width),
        f"CMP_{width}.v": emit_comparator_module(f"CMP_{width}", width),
        f"{module_name}.v": emit_minmax_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_alu_benchmark(width: int) -> Dict[str, str]:
    module_name = f"ALU_{width}"
    ports = (
        f"  input wire [{width - 1}:0] a,\n"
        f"  input wire [{width - 1}:0] b,\n"
        "  input wire [2:0] op,\n"
        f"  output wire [{width - 1}:0] result,\n"
        "  output wire carry_out,\n"
        "  output wire eq,\n"
        "  output wire lt"
    )
    body = [f"  {module_name} dut(.a(a), .b(b), .op(op), .result(result), .carry_out(carry_out), .eq(eq), .lt(lt));"]
    return {
        f"RCA_{width}.v": emit_rca_module(f"RCA_{width}", width),
        f"ADD_SUB_{width}.v": emit_addsub_module(f"ADD_SUB_{width}", width),
        f"XOR_BUS_{width}.v": emit_xor_bus_module(f"XOR_BUS_{width}", width),
        f"CMP_{width}.v": emit_comparator_module(f"CMP_{width}", width),
        f"{module_name}.v": emit_alu_module(module_name, width),
        "top.v": verilog_module("top", ports, body),
    }


def build_ascon_sbox_benchmark() -> Dict[str, str]:
    ports = "  input wire [4:0] in,\n  output wire [4:0] out"
    body = [
        "  wire a0, a1, a2, a3, a4;",
        "  wire na0, na1, na2, na3, na4;",
        "  wire t0, t1, t2, t3, t4;",
        "  wire b0, b1, b2, b3, b4;",
        "  wire c0, c1, c2, c3;",
        "",
        "  XOR_CELL prep0(.x(in[0]), .y(in[4]), .op(a0));",
        "  assign a1 = in[1];",
        "  XOR_CELL prep2(.x(in[2]), .y(in[1]), .op(a2));",
        "  assign a3 = in[3];",
        "  XOR_CELL prep4(.x(in[4]), .y(in[3]), .op(a4));",
        "",
        "  NOT inv0(.a(a0), .inverted(na0));",
        "  NOT inv1(.a(a1), .inverted(na1));",
        "  NOT inv2(.a(a2), .inverted(na2));",
        "  NOT inv3(.a(a3), .inverted(na3));",
        "  NOT inv4(.a(a4), .inverted(na4));",
        "",
        "  AND and0(.a(na0), .b(a1), .result(t0));",
        "  AND and1(.a(na1), .b(a2), .result(t1));",
        "  AND and2(.a(na2), .b(a3), .result(t2));",
        "  AND and3(.a(na3), .b(a4), .result(t3));",
        "  AND and4(.a(na4), .b(a0), .result(t4));",
        "",
        "  XOR_CELL mix0(.x(a0), .y(t1), .op(b0));",
        "  XOR_CELL mix1(.x(a1), .y(t2), .op(b1));",
        "  XOR_CELL mix2(.x(a2), .y(t3), .op(b2));",
        "  XOR_CELL mix3(.x(a3), .y(t4), .op(b3));",
        "  XOR_CELL mix4(.x(a4), .y(t0), .op(b4));",
        "",
        "  XOR_CELL fin1(.x(b1), .y(b0), .op(c1));",
        "  XOR_CELL fin0(.x(b0), .y(b4), .op(c0));",
        "  XOR_CELL fin3(.x(b3), .y(b2), .op(c3));",
        "  NOT inv_out2(.a(b2), .inverted(c2));",
        "",
        "  assign out = {b4, c3, c2, c1, c0};",
    ]
    return {"top.v": verilog_module("top", ports, body)}


def build_chacha_qr_benchmark() -> Dict[str, str]:
    width = 32
    ports = (
        "  input wire [31:0] a_in,\n"
        "  input wire [31:0] b_in,\n"
        "  input wire [31:0] c_in,\n"
        "  input wire [31:0] d_in,\n"
        "  output wire [31:0] a_out,\n"
        "  output wire [31:0] b_out,\n"
        "  output wire [31:0] c_out,\n"
        "  output wire [31:0] d_out"
    )
    body = [
        "  wire [31:0] a1;",
        "  wire [31:0] d1;",
        "  wire [31:0] d1_rot;",
        "  wire [31:0] c1;",
        "  wire [31:0] b1;",
        "  wire [31:0] b1_rot;",
        "  wire [31:0] a2;",
        "  wire [31:0] d2;",
        "  wire [31:0] d2_rot;",
        "  wire [31:0] c2;",
        "  wire [31:0] b2;",
        "",
        "  wire carry_add0;",
        "  wire carry_add1;",
        "  wire carry_add2;",
        "  wire carry_add3;",
        "",
        "  RCA_32 add0(.a(a_in), .b(b_in), .cin(1'b0), .sum(a1), .cout(carry_add0));",
        "  XOR_BUS_32 xor0(.a(d_in), .b(a1), .y(d1));",
        "  assign d1_rot = {d1[15:0], d1[31:16]};",
        "  RCA_32 add1(.a(c_in), .b(d1_rot), .cin(1'b0), .sum(c1), .cout(carry_add1));",
        "  XOR_BUS_32 xor1(.a(b_in), .b(c1), .y(b1));",
        "  assign b1_rot = {b1[19:0], b1[31:20]};",
        "  RCA_32 add2(.a(a1), .b(b1_rot), .cin(1'b0), .sum(a2), .cout(carry_add2));",
        "  XOR_BUS_32 xor2(.a(d1_rot), .b(a2), .y(d2));",
        "  assign d2_rot = {d2[23:0], d2[31:24]};",
        "  RCA_32 add3(.a(c1), .b(d2_rot), .cin(1'b0), .sum(c2), .cout(carry_add3));",
        "  XOR_BUS_32 xor3(.a(b1_rot), .b(c2), .y(b2));",
        "  assign b_out = {b2[24:0], b2[31:25]};",
        "  assign a_out = a2;",
        "  assign c_out = c2;",
        "  assign d_out = d2_rot;",
    ]
    return {
        f"RCA_{width}.v": emit_rca_module(f"RCA_{width}", width),
        f"XOR_BUS_{width}.v": emit_xor_bus_module(f"XOR_BUS_{width}", width),
        "top.v": verilog_module("top", ports, body),
    }


def build_generated_benchmark(name: str) -> Dict[str, str]:
    if name.startswith("rca_"):
        return build_rca_benchmark(int(name.split("_")[1]))
    if name == "adder_subtractor_16":
        return build_adder_subtractor_benchmark(16)
    if name == "accumulator_16":
        return build_accumulator_benchmark(16)
    if name == "csa_tree_16":
        return build_csa_tree_benchmark(16)
    if name == "carry_select_16":
        return build_carry_select_benchmark(16, 4)
    if name == "carry_skip_16":
        return build_carry_skip_benchmark(16, 4)
    if name == "cla_16":
        return build_cla_benchmark(16)
    if name.startswith("array_multiplier_"):
        return build_array_multiplier_benchmark(int(name.split("_")[-1]))
    if name == "wallace_multiplier_16":
        return build_wallace_multiplier_benchmark(16)
    if name == "mac_8":
        return build_mac_benchmark(8)
    if name == "mac_16":
        return build_mac_benchmark(16)
    if name == "popcount_32":
        return build_popcount_benchmark(32)
    if name == "alu_8":
        return build_alu_benchmark(8)
    if name == "alu_16":
        return build_alu_benchmark(16)
    if name == "comparator_16":
        return build_comparator_benchmark(16)
    if name == "minmax_16":
        return build_minmax_benchmark(16)
    if name == "ascon_sbox":
        return build_ascon_sbox_benchmark()
    if name == "chacha_qr_32":
        return build_chacha_qr_benchmark()
    raise ValueError(f"unsupported generated benchmark: {name}")


def write_generated_benchmark(implementation: str, spec: BenchmarkSpec, manifest_rows: List[Dict[str, str]]) -> None:
    dst_dir = SUITE_ROOT / implementation / spec.name
    dst_dir.mkdir(parents=True, exist_ok=True)
    copy_common_cells(implementation, dst_dir)
    for filename, content in build_generated_benchmark(spec.name).items():
        write_text(dst_dir / filename, content)
    manifest_rows.append(
        {
            "benchmark": spec.name,
            "family": spec.family,
            "description": spec.description,
            "implementation": implementation,
            "src_dir": str(dst_dir),
            "top": spec.top,
        }
    )


def wrap_existing_benchmark(implementation: str, spec: BenchmarkSpec, manifest_rows: List[Dict[str, str]]) -> None:
    src_dir = ROOT / "implementations" / implementation / spec.name
    dst_dir = SUITE_ROOT / implementation / spec.name
    shutil.copytree(src_dir, dst_dir)

    if spec.name == "marx2":
        ports = (
            "  input wire [31:0] in,\n"
            "  output wire [7:0] out0,\n"
            "  output wire [7:0] out1,\n"
            "  output wire [7:0] out2,\n"
            "  output wire [7:0] out3"
        )
        body = ["  marx2 dut(.in(in), .out0(out0), .out1(out1), .out2(out2), .out3(out3));"]
    elif spec.name == "speckey":
        ports = (
            "  input wire [31:0] in,\n"
            "  output wire [15:0] out_right,\n"
            "  output wire [15:0] out_left"
        )
        body = ["  speckey dut(.in(in), .out_right(out_right), .out_left(out_left));"]
    else:
        ports = (
            "  input wire [31:0] in,\n"
            "  output wire [15:0] left,\n"
            "  output wire [15:0] right,\n"
            "  output wire [15:0] debug_key"
        )
        body = ["  SPECK dut(.in(in), .left(left), .right(right), .debug_key(debug_key));"]

    write_text(dst_dir / "top.v", verilog_module("top", ports, body))
    manifest_rows.append(
        {
            "benchmark": spec.name,
            "family": spec.family,
            "description": spec.description,
            "implementation": implementation,
            "src_dir": str(dst_dir),
            "top": spec.top,
        }
    )


def main() -> int:
    if SUITE_ROOT.exists():
        shutil.rmtree(SUITE_ROOT)
    SUITE_ROOT.mkdir(parents=True, exist_ok=True)

    manifest_rows: List[Dict[str, str]] = []
    for implementation in IMPLEMENTATIONS:
        for spec in BENCHMARK_SPECS:
            if spec.name in {"marx2", "speckey", "speck"}:
                wrap_existing_benchmark(implementation, spec, manifest_rows)
            else:
                write_generated_benchmark(implementation, spec, manifest_rows)

    manifest_path = SUITE_ROOT / "manifest.csv"
    with manifest_path.open("w", newline="") as fh:
        writer = csv.DictWriter(
            fh,
            fieldnames=["benchmark", "family", "description", "implementation", "src_dir", "top"],
        )
        writer.writeheader()
        writer.writerows(manifest_rows)

    readme = textwrap.dedent(
        f"""
        # Extension Suite

        This directory is autogenerated by `scripts/generate_extension_suite.py`.

        Contents:
        - one self-contained Verilog directory per `implementation/benchmark`
        - `manifest.csv` describing the evaluation cases

        Do not edit files here manually. Regenerate the suite instead.
        """
    ).strip()
    write_text(SUITE_ROOT / "README.md", readme)
    print(f"[done] generated suite at {SUITE_ROOT}")
    print(f"[done] wrote manifest {manifest_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
