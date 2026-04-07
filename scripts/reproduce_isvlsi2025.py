#!/usr/bin/env python3
from __future__ import annotations

import csv
import re
import subprocess
import sys
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from typing import Dict, List


ROOT = Path(__file__).resolve().parent.parent
PART = "xc7s100fgga676-2"
VIVADO_TCL = ROOT / "flows" / "vivado" / "run_nonproject.tcl"
RUN_ROOT = ROOT / "runs" / "repro_isvlsi2025"
RESULTS_CSV = ROOT / "results_repro_isvlsi2025.csv"
SUMMARY_MD = ROOT / "results_repro_isvlsi2025.md"

PRESERVE_SYNTH_OPTS = [
    "-flatten_hierarchy",
    "none",
    "-directive",
    "AreaOptimized_medium",
    "-global_retiming",
    "off",
    "-keep_equivalent_registers",
    "-resource_sharing",
    "off",
    "-control_set_opt_threshold",
    "0",
    "-no_lc",
    "-no_srlextract",
    "-shreg_min_size",
    "1",
]

PRIMITIVES = {"AND", "OR", "NOT", "maj", "min"}
SKIP_TYPES = {
    "module",
    "wire",
    "input",
    "output",
    "assign",
    "localparam",
    "parameter",
    "reg",
    "logic",
    "begin",
    "end",
    "if",
    "for",
    "case",
    "always",
    "generate",
    "genvar",
}


@dataclass(frozen=True)
class Case:
    benchmark: str
    implementation: str
    src_dir: Path
    top: str
    synth_opts: List[str]


PAPER = {
    ("rca8", "aoig"): {"gates": 139, "lut_total": 104, "lut1": 32, "lut2": 72, "inv": 32, "signal_power_w": 0.260, "logic_power_w": 0.183, "delay_ns": 10.807},
    ("rca8", "mig"): {"gates": 139, "lut_total": 104, "lut1": 32, "lut2": 72, "inv": 32, "signal_power_w": 0.259, "logic_power_w": 0.184, "delay_ns": 10.754},
    ("rca8", "mmig"): {"gates": 91, "lut_total": 56, "lut1": 0, "lut2": 56, "inv": 0, "signal_power_w": 0.230, "logic_power_w": 0.147, "delay_ns": 10.002},
    ("rca16", "aoig"): {"gates": 275, "lut_total": 208, "lut1": 64, "lut2": 144, "inv": 64, "signal_power_w": 0.600, "logic_power_w": 0.384, "delay_ns": 19.548},
    ("rca16", "mig"): {"gates": 275, "lut_total": 208, "lut1": 64, "lut2": 144, "inv": 64, "signal_power_w": 0.610, "logic_power_w": 0.367, "delay_ns": 19.559},
    ("rca16", "mmig"): {"gates": 179, "lut_total": 112, "lut1": 0, "lut2": 112, "inv": 0, "signal_power_w": 0.563, "logic_power_w": 0.306, "delay_ns": 10.085},
    ("marx2", "aoig"): {"gates": 332, "lut_total": 264, "lut1": 92, "lut2": 172, "inv": 92, "signal_power_w": 0.713, "logic_power_w": 0.467, "delay_ns": 8.460},
    ("marx2", "mig"): {"gates": 332, "lut_total": 264, "lut1": 92, "lut2": 172, "inv": 92, "signal_power_w": 0.724, "logic_power_w": 0.476, "delay_ns": 8.219},
    ("marx2", "mmig"): {"gates": 230, "lut_total": 166, "lut1": 16, "lut2": 150, "inv": 16, "signal_power_w": 0.722, "logic_power_w": 0.451, "delay_ns": 7.600},
    ("speckey", "aoig"): {"gates": 342, "lut_total": 278, "lut1": 94, "lut2": 184, "inv": 94, "signal_power_w": 0.717, "logic_power_w": 0.501, "delay_ns": 8.436},
    ("speckey", "mig"): {"gates": 342, "lut_total": 278, "lut1": 94, "lut2": 184, "inv": 94, "signal_power_w": 0.725, "logic_power_w": 0.501, "delay_ns": 8.376},
    ("speckey", "mmig"): {"gates": 235, "lut_total": 171, "lut1": 16, "lut2": 155, "inv": 16, "signal_power_w": 0.691, "logic_power_w": 0.467, "delay_ns": 8.071},
}


CASES = [
    Case("rca8", "aoig", ROOT / "implementations" / "aoig" / "marx2", "Adder", PRESERVE_SYNTH_OPTS),
    Case("rca8", "mig", ROOT / "implementations" / "mig" / "marx2", "Adder", PRESERVE_SYNTH_OPTS),
    Case("rca8", "mmig", ROOT / "implementations" / "mmig" / "marx2", "Adder", PRESERVE_SYNTH_OPTS),
    Case("rca16", "aoig", ROOT / "implementations" / "aoig" / "speckey", "Adder", PRESERVE_SYNTH_OPTS),
    Case("rca16", "mig", ROOT / "implementations" / "mig" / "speckey", "Adder", PRESERVE_SYNTH_OPTS),
    Case("rca16", "mmig", ROOT / "implementations" / "mmig" / "speckey", "Adder", PRESERVE_SYNTH_OPTS),
    Case("marx2", "aoig", ROOT / "implementations" / "aoig" / "marx2", "marx2", PRESERVE_SYNTH_OPTS),
    Case("marx2", "mig", ROOT / "implementations" / "mig" / "marx2", "marx2", PRESERVE_SYNTH_OPTS),
    Case("marx2", "mmig", ROOT / "implementations" / "mmig" / "marx2", "marx2", PRESERVE_SYNTH_OPTS),
    Case("speckey", "aoig", ROOT / "implementations" / "aoig" / "speckey", "speckey", PRESERVE_SYNTH_OPTS),
    Case("speckey", "mig", ROOT / "implementations" / "mig" / "speckey", "speckey", PRESERVE_SYNTH_OPTS),
    Case("speckey", "mmig", ROOT / "implementations" / "mmig" / "speckey", "speckey", PRESERVE_SYNTH_OPTS),
]


def load_modules(src_dir: Path) -> Dict[str, List[str]]:
    modules: Dict[str, List[str]] = {}
    module_name = None
    body: List[str] = []
    for path in sorted(src_dir.glob("*.v")):
        text = path.read_text()
        for raw_line in text.splitlines():
            line = raw_line.split("//", 1)[0].strip()
            if not line:
                continue
            m = re.match(r"module\s+([A-Za-z_][A-Za-z0-9_]*)\b", line)
            if m:
                module_name = m.group(1)
                body = []
                continue
            if line.startswith("endmodule"):
                if module_name is not None:
                    modules[module_name] = body[:]
                module_name = None
                body = []
                continue
            if module_name is not None:
                body.append(line)
    return modules


def count_primitives(src_dir: Path, top: str) -> Dict[str, int]:
    modules = load_modules(src_dir)

    @lru_cache(maxsize=None)
    def expand(module_name: str) -> Dict[str, int]:
        counts = {name: 0 for name in PRIMITIVES}
        total = 0
        for line in modules.get(module_name, []):
            inst = re.match(r"([A-Za-z_][A-Za-z0-9_]*)\s+[A-Za-z_][A-Za-z0-9_]*\s*\(", line)
            if not inst:
                continue
            mod_type = inst.group(1)
            if mod_type in SKIP_TYPES:
                continue
            if mod_type in PRIMITIVES:
                counts[mod_type] += 1
                total += 1
            elif mod_type in modules:
                nested = expand(mod_type)
                total += nested["total_gates"]
                for name in PRIMITIVES:
                    counts[name] += nested[name]
        counts["total_gates"] = total
        counts["inv"] = counts["NOT"]
        return counts

    if top not in modules:
        return {"total_gates": 0, "inv": 0}
    return expand(top)


def parse_utilization(report: Path) -> Dict[str, float]:
    text = report.read_text()
    data: Dict[str, float] = {"lut_total": None, "lut1": 0, "lut2": 0}

    m = re.search(r"\|\s*Slice LUTs\*?\s*\|\s*([0-9]+)\s*\|", text)
    if m:
        data["lut_total"] = int(m.group(1))

    for lut_name in ("LUT1", "LUT2"):
        m = re.search(rf"\|\s*{lut_name}\s*\|\s*([0-9]+)\s*\|", text)
        if m:
            data[lut_name.lower()] = int(m.group(1))
    return data


def parse_power(report: Path) -> Dict[str, float]:
    text = report.read_text()
    data = {"logic_power_w": None, "signal_power_w": None}

    m = re.search(r"\|\s*Slice Logic\s*\|\s*([0-9.]+)\s*\|", text)
    if m:
        data["logic_power_w"] = float(m.group(1))

    m = re.search(r"\|\s*Signals\s*\|\s*([0-9.]+)\s*\|", text)
    if m:
        data["signal_power_w"] = float(m.group(1))
    return data


def parse_timing(report: Path) -> Dict[str, float]:
    text = report.read_text()
    delays = [float(x) for x in re.findall(r"Data Path Delay:\s*([0-9.]+)ns", text)]
    return {"delay_ns": max(delays) if delays else None}


def run_case(case: Case) -> Dict[str, object]:
    out_dir = RUN_ROOT / case.benchmark / case.implementation
    out_dir.mkdir(parents=True, exist_ok=True)

    cmd = [
        "vivado",
        "-mode",
        "batch",
        "-nojournal",
        "-nolog",
        "-notrace",
        "-source",
        str(VIVADO_TCL),
        "-tclargs",
        str(case.src_dir),
        case.top,
        PART,
        str(out_dir),
        *case.synth_opts,
    ]

    print(f"[run] {case.benchmark}/{case.implementation}", flush=True)
    subprocess.run(cmd, check=True)

    util = parse_utilization(out_dir / "synth_utilization.rpt")
    power = parse_power(out_dir / "power_routed.rpt")
    timing = parse_timing(out_dir / "timing_paths.rpt")
    struct = count_primitives(case.src_dir, case.top)
    paper = PAPER.get((case.benchmark, case.implementation), {})

    row: Dict[str, object] = {
        "benchmark": case.benchmark,
        "implementation": case.implementation,
        "src_dir": str(case.src_dir),
        "top": case.top,
        "vivado_part": PART,
        "synth_opts": " ".join(case.synth_opts),
        "lut_metric_source": "synth_utilization.rpt",
        "delay_metric_source": "timing_paths.rpt:max_data_path_delay",
        "gates_reproduced": struct.get("total_gates"),
        "inv_reproduced": struct.get("inv"),
        "lut_total_reproduced": util.get("lut_total"),
        "lut1_reproduced": util.get("lut1"),
        "lut2_reproduced": util.get("lut2"),
        "signal_power_w_reproduced": power.get("signal_power_w"),
        "logic_power_w_reproduced": power.get("logic_power_w"),
        "delay_ns_reproduced": timing.get("delay_ns"),
        "gates_paper": paper.get("gates"),
        "inv_paper": paper.get("inv"),
        "lut_total_paper": paper.get("lut_total"),
        "lut1_paper": paper.get("lut1"),
        "lut2_paper": paper.get("lut2"),
        "signal_power_w_paper": paper.get("signal_power_w"),
        "logic_power_w_paper": paper.get("logic_power_w"),
        "delay_ns_paper": paper.get("delay_ns"),
    }
    return row


def write_outputs(rows: List[Dict[str, object]]) -> None:
    fieldnames = list(rows[0].keys())
    with RESULTS_CSV.open("w", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)

    with SUMMARY_MD.open("w") as fh:
        fh.write("# ISVLSI 2025 Reproduction Attempt\n\n")
        fh.write("Notes:\n")
        fh.write("- `LUT` is parsed from `synth_utilization.rpt`.\n")
        fh.write("- `Delay(ns)` is the maximum input-to-output `Data Path Delay` from `timing_paths.rpt`.\n")
        fh.write("- `Gates` is the structural primitive-instance count in the normalized local Verilog, so it does not exactly match the paper's gate-count methodology.\n\n")
        fh.write("| Benchmark | Impl | Gates | Paper Gates | LUT | Paper LUT | INV | Paper INV | Delay(ns) | Paper Delay(ns) |\n")
        fh.write("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n")
        for row in rows:
            fh.write(
                f"| {row['benchmark']} | {row['implementation']} | "
                f"{row['gates_reproduced']} | {row['gates_paper']} | "
                f"{row['lut_total_reproduced']} | {row['lut_total_paper']} | "
                f"{row['inv_reproduced']} | {row['inv_paper']} | "
                f"{row['delay_ns_reproduced']} | {row['delay_ns_paper']} |\n"
            )


def main() -> int:
    RUN_ROOT.mkdir(parents=True, exist_ok=True)
    rows = []
    for case in CASES:
        rows.append(run_case(case))
    write_outputs(rows)
    print(f"[done] wrote {RESULTS_CSV}")
    print(f"[done] wrote {SUMMARY_MD}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
