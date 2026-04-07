#!/usr/bin/env python3
from __future__ import annotations

import argparse
import csv
import math
import re
import subprocess
import sys
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from typing import Dict, Iterable, List, Optional

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd


ROOT = Path(__file__).resolve().parent.parent
SUITE_ROOT = ROOT / "generated" / "extension_suite"
MANIFEST = SUITE_ROOT / "manifest.csv"
VIVADO_TCL = ROOT / "flows" / "vivado" / "run_nonproject.tcl"
DEFAULT_ARTIFACT_ROOT = ROOT / "artifacts" / "paper_extension"
DEFAULT_PART = "xc7s100fgga676-2"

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

METRIC_COLUMNS = [
    "gates",
    "inv",
    "lut_total",
    "dynamic_power_w",
    "delay_ns",
]

LOWER_IS_BETTER = {
    "gates": True,
    "inv": True,
    "lut_total": True,
    "dynamic_power_w": True,
    "delay_ns": True,
}

SMOKE_BENCHMARKS = [
    "rca_32",
    "array_multiplier_8",
    "ascon_sbox",
    "speckey",
]


@dataclass(frozen=True)
class Case:
    benchmark: str
    family: str
    description: str
    implementation: str
    src_dir: Path
    top: str


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run the generated mMIG extension suite.")
    parser.add_argument("--part", default=DEFAULT_PART, help="Vivado FPGA part name")
    parser.add_argument(
        "--artifact-root",
        default=str(DEFAULT_ARTIFACT_ROOT),
        help="Output directory for runs, tables, and plots",
    )
    parser.add_argument(
        "--benchmarks",
        default="",
        help="Comma-separated benchmark filter",
    )
    parser.add_argument(
        "--families",
        default="",
        help="Comma-separated family filter",
    )
    parser.add_argument(
        "--implementations",
        default="aoig,mig,mmig",
        help="Comma-separated implementation filter",
    )
    parser.add_argument(
        "--smoke",
        action="store_true",
        help="Run a small subset for validation",
    )
    parser.add_argument(
        "--reuse",
        action="store_true",
        help="Reuse existing report directories when present",
    )
    return parser.parse_args()


def load_cases() -> List[Case]:
    if not MANIFEST.exists():
        raise FileNotFoundError(f"missing manifest: {MANIFEST}")
    rows: List[Case] = []
    with MANIFEST.open() as fh:
        reader = csv.DictReader(fh)
        for row in reader:
            rows.append(
                Case(
                    benchmark=row["benchmark"],
                    family=row["family"],
                    description=row["description"],
                    implementation=row["implementation"],
                    src_dir=Path(row["src_dir"]),
                    top=row["top"],
                )
            )
    return rows


def split_csv_arg(value: str) -> List[str]:
    return [item.strip() for item in value.split(",") if item.strip()]


def filter_cases(cases: List[Case], args: argparse.Namespace) -> List[Case]:
    benchmarks = set(split_csv_arg(args.benchmarks))
    families = set(split_csv_arg(args.families))
    implementations = set(split_csv_arg(args.implementations))

    if args.smoke:
        benchmarks.update(SMOKE_BENCHMARKS)

    filtered: List[Case] = []
    for case in cases:
        if benchmarks and case.benchmark not in benchmarks:
            continue
        if families and case.family not in families:
            continue
        if implementations and case.implementation not in implementations:
            continue
        filtered.append(case)
    return filtered


def load_modules(src_dir: Path) -> Dict[str, List[str]]:
    modules: Dict[str, List[str]] = {}
    module_name = None
    body: List[str] = []
    for path in sorted(src_dir.rglob("*.v")):
        text = path.read_text()
        for raw_line in text.splitlines():
            line = raw_line.split("//", 1)[0].strip()
            if not line:
                continue
            match = re.match(r"module\s+([A-Za-z_][A-Za-z0-9_]*)\b", line)
            if match:
                module_name = match.group(1)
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
                for primitive in PRIMITIVES:
                    counts[primitive] += nested[primitive]
        counts["total_gates"] = total
        counts["inv"] = counts["NOT"]
        return counts

    if top not in modules:
        return {"total_gates": 0, "inv": 0}
    return expand(top)


def parse_utilization(report: Path) -> Dict[str, Optional[float]]:
    text = report.read_text()
    data: Dict[str, Optional[float]] = {"lut_total": None, "lut1": 0, "lut2": 0}
    match = re.search(r"\|\s*Slice LUTs\*?\s*\|\s*([0-9]+)\s*\|", text)
    if match:
        data["lut_total"] = int(match.group(1))
    for lut_name in ("LUT1", "LUT2"):
        match = re.search(rf"\|\s*{lut_name}\s*\|\s*([0-9]+)\s*\|", text)
        if match:
            data[lut_name.lower()] = int(match.group(1))
    return data


def parse_power(report: Path) -> Dict[str, Optional[float]]:
    text = report.read_text()
    logic = None
    signal = None
    match = re.search(r"\|\s*Slice Logic\s*\|\s*([0-9.]+)\s*\|", text)
    if match:
        logic = float(match.group(1))
    match = re.search(r"\|\s*Signals\s*\|\s*([0-9.]+)\s*\|", text)
    if match:
        signal = float(match.group(1))
    dynamic = None
    if logic is not None and signal is not None:
        dynamic = logic + signal
    return {
        "logic_power_w": logic,
        "signal_power_w": signal,
        "dynamic_power_w": dynamic,
    }


def parse_timing(report: Path) -> Dict[str, Optional[float]]:
    text = report.read_text()
    delays = [float(item) for item in re.findall(r"Data Path Delay:\s*([0-9.]+)ns", text)]
    return {"delay_ns": max(delays) if delays else None}


def report_files_exist(out_dir: Path) -> bool:
    required = [
        out_dir / "synth_utilization.rpt",
        out_dir / "power_routed.rpt",
        out_dir / "timing_paths.rpt",
    ]
    return all(path.exists() for path in required)


def run_case(case: Case, part: str, artifact_root: Path, reuse: bool) -> Dict[str, object]:
    out_dir = artifact_root / "runs" / case.benchmark / case.implementation
    out_dir.mkdir(parents=True, exist_ok=True)
    if not reuse or not report_files_exist(out_dir):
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
            part,
            str(out_dir),
            *PRESERVE_SYNTH_OPTS,
        ]
        print(f"[run] {case.benchmark}/{case.implementation}", flush=True)
        subprocess.run(cmd, check=True)
    else:
        print(f"[reuse] {case.benchmark}/{case.implementation}", flush=True)

    util = parse_utilization(out_dir / "synth_utilization.rpt")
    power = parse_power(out_dir / "power_routed.rpt")
    timing = parse_timing(out_dir / "timing_paths.rpt")
    struct = count_primitives(case.src_dir, case.top)

    return {
        "benchmark": case.benchmark,
        "family": case.family,
        "description": case.description,
        "implementation": case.implementation,
        "src_dir": str(case.src_dir),
        "top": case.top,
        "part": part,
        "gates": struct.get("total_gates"),
        "inv": struct.get("inv"),
        "lut_total": util.get("lut_total"),
        "lut1": util.get("lut1"),
        "lut2": util.get("lut2"),
        "logic_power_w": power.get("logic_power_w"),
        "signal_power_w": power.get("signal_power_w"),
        "dynamic_power_w": power.get("dynamic_power_w"),
        "delay_ns": timing.get("delay_ns"),
        "run_dir": str(out_dir),
        "synth_opts": " ".join(PRESERVE_SYNTH_OPTS),
    }


def safe_ratio(value: object, baseline: object) -> Optional[float]:
    if value in (None, "") or baseline in (None, "", 0):
        return None
    return float(value) / float(baseline)


def geometric_mean(values: Iterable[Optional[float]]) -> Optional[float]:
    filtered = [value for value in values if value is not None and value > 0]
    if not filtered:
        return None
    return math.exp(sum(math.log(value) for value in filtered) / len(filtered))


def build_normalized(rows: List[Dict[str, object]]) -> List[Dict[str, object]]:
    by_benchmark: Dict[str, Dict[str, Dict[str, object]]] = {}
    for row in rows:
        by_benchmark.setdefault(str(row["benchmark"]), {})[str(row["implementation"])] = row

    normalized: List[Dict[str, object]] = []
    for benchmark, impl_rows in by_benchmark.items():
        baseline = impl_rows.get("aoig")
        if baseline is None:
            continue
        for implementation in ("aoig", "mig", "mmig"):
            row = impl_rows.get(implementation)
            if row is None:
                continue
            normalized_row: Dict[str, object] = {
                "benchmark": benchmark,
                "family": row["family"],
                "implementation": implementation,
            }
            for metric in METRIC_COLUMNS + ["logic_power_w", "signal_power_w"]:
                normalized_row[f"{metric}_ratio_to_aoig"] = safe_ratio(row.get(metric), baseline.get(metric))
            normalized.append(normalized_row)
    return normalized


def build_ordering_summary(rows: List[Dict[str, object]]) -> List[Dict[str, object]]:
    by_benchmark: Dict[str, Dict[str, Dict[str, object]]] = {}
    for row in rows:
        by_benchmark.setdefault(str(row["benchmark"]), {})[str(row["implementation"])] = row

    summary_rows: List[Dict[str, object]] = []
    for benchmark, impl_rows in by_benchmark.items():
        aoig = impl_rows.get("aoig")
        mig = impl_rows.get("mig")
        mmig = impl_rows.get("mmig")
        if not aoig or not mig or not mmig:
            continue
        for metric in METRIC_COLUMNS:
            a = aoig.get(metric)
            m = mig.get(metric)
            mm = mmig.get(metric)
            strict = None
            weak = None
            if a is not None and m is not None and mm is not None:
                if LOWER_IS_BETTER[metric]:
                    strict = (a > m) and (m > mm)
                    weak = (a >= m) and (m >= mm)
                else:
                    strict = (a < m) and (m < mm)
                    weak = (a <= m) and (m <= mm)
            summary_rows.append(
                {
                    "benchmark": benchmark,
                    "family": aoig["family"],
                    "metric": metric,
                    "aoig": a,
                    "mig": m,
                    "mmig": mm,
                    "strict_order": strict,
                    "weak_order": weak,
                }
            )
    return summary_rows


def build_geomean_summary(normalized_rows: List[Dict[str, object]]) -> List[Dict[str, object]]:
    frame = pd.DataFrame(normalized_rows)
    if frame.empty:
        return []
    rows: List[Dict[str, object]] = []
    for family in ["all", *sorted(frame["family"].dropna().unique())]:
        family_frame = frame if family == "all" else frame[frame["family"] == family]
        for implementation in ("mig", "mmig"):
            impl_frame = family_frame[family_frame["implementation"] == implementation]
            if impl_frame.empty:
                continue
            row: Dict[str, object] = {"family": family, "implementation": implementation}
            for metric in METRIC_COLUMNS:
                row[f"{metric}_ratio_to_aoig_geomean"] = geometric_mean(
                    impl_frame[f"{metric}_ratio_to_aoig"].tolist()
                )
            rows.append(row)
    return rows


def write_csv(path: Path, rows: List[Dict[str, object]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if not rows:
        path.write_text("")
        return
    with path.open("w", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)


def write_markdown(path: Path, rows: List[Dict[str, object]], columns: List[str], title: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [f"# {title}", "", "| " + " | ".join(columns) + " |", "| " + " | ".join(["---"] * len(columns)) + " |"]
    for row in rows:
        values = []
        for column in columns:
            value = row.get(column)
            if isinstance(value, float):
                values.append(f"{value:.4f}")
            else:
                values.append("" if value is None else str(value))
        lines.append("| " + " | ".join(values) + " |")
    path.write_text("\n".join(lines) + "\n")


def make_ordered_frame(rows: List[Dict[str, object]], benchmark_order: Dict[str, int]) -> pd.DataFrame:
    frame = pd.DataFrame(rows)
    if frame.empty:
        return frame
    frame["benchmark_order"] = frame["benchmark"].map(benchmark_order)
    frame = frame.sort_values(["benchmark_order", "implementation"]).reset_index(drop=True)
    return frame


def plot_ratio(normalized_frame: pd.DataFrame, metric: str, output: Path, title: str) -> None:
    plot_frame = normalized_frame[normalized_frame["implementation"].isin(["mig", "mmig"])].copy()
    if plot_frame.empty:
        return
    benchmarks = plot_frame["benchmark"].drop_duplicates().tolist()
    pivot = plot_frame.pivot(index="benchmark", columns="implementation", values=f"{metric}_ratio_to_aoig")
    pivot = pivot.reindex(benchmarks)

    x = range(len(pivot.index))
    width = 0.36
    fig, ax = plt.subplots(figsize=(max(12, len(pivot.index) * 0.6), 6))
    mig_values = pivot.get("mig", pd.Series(index=pivot.index, dtype=float)).fillna(0)
    mmig_values = pivot.get("mmig", pd.Series(index=pivot.index, dtype=float)).fillna(0)
    ax.bar([item - width / 2 for item in x], mig_values, width=width, label="MIG/AOIG", color="#d97a00")
    ax.bar([item + width / 2 for item in x], mmig_values, width=width, label="mMIG/AOIG", color="#00785a")
    ax.axhline(1.0, color="#333333", linewidth=1.0, linestyle="--")
    ax.set_xticks(list(x))
    ax.set_xticklabels(list(pivot.index), rotation=60, ha="right")
    ax.set_ylabel("Normalized Ratio")
    ax.set_title(title)
    ax.legend()
    fig.tight_layout()
    output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output, dpi=200)
    plt.close(fig)


def plot_raw_metric(raw_frame: pd.DataFrame, metric: str, output: Path, title: str) -> None:
    if raw_frame.empty:
        return
    benchmarks = raw_frame["benchmark"].drop_duplicates().tolist()
    pivot = raw_frame.pivot(index="benchmark", columns="implementation", values=metric)
    pivot = pivot.reindex(benchmarks)
    x = range(len(pivot.index))
    width = 0.26
    fig, ax = plt.subplots(figsize=(max(12, len(pivot.index) * 0.6), 6))
    colors = {"aoig": "#8b2f2f", "mig": "#d97a00", "mmig": "#00785a"}
    for idx, implementation in enumerate(["aoig", "mig", "mmig"]):
        values = pivot.get(implementation, pd.Series(index=pivot.index, dtype=float)).fillna(0)
        offset = (idx - 1) * width
        ax.bar([item + offset for item in x], values, width=width, label=implementation.upper(), color=colors[implementation])
    ax.set_xticks(list(x))
    ax.set_xticklabels(list(pivot.index), rotation=60, ha="right")
    ax.set_ylabel(metric)
    ax.set_title(title)
    ax.legend()
    fig.tight_layout()
    output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output, dpi=200)
    plt.close(fig)


def plot_geomean(geomean_frame: pd.DataFrame, output: Path) -> None:
    if geomean_frame.empty:
        return
    overall = geomean_frame[geomean_frame["family"] == "all"]
    if overall.empty:
        return
    metrics = METRIC_COLUMNS
    implementations = ["mig", "mmig"]
    x = range(len(metrics))
    width = 0.36
    fig, ax = plt.subplots(figsize=(10, 5))
    for idx, implementation in enumerate(implementations):
        row = overall[overall["implementation"] == implementation]
        if row.empty:
            continue
        values = [row.iloc[0][f"{metric}_ratio_to_aoig_geomean"] or 0 for metric in metrics]
        offset = -width / 2 if implementation == "mig" else width / 2
        ax.bar([item + offset for item in x], values, width=width, label=implementation.upper())
    ax.axhline(1.0, color="#333333", linewidth=1.0, linestyle="--")
    ax.set_xticks(list(x))
    ax.set_xticklabels(metrics, rotation=20, ha="right")
    ax.set_ylabel("Geometric Mean Ratio to AOIG")
    ax.set_title("Overall Geometric Mean Ratios")
    ax.legend()
    fig.tight_layout()
    output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output, dpi=200)
    plt.close(fig)


def plot_order_passes(order_frame: pd.DataFrame, output: Path) -> None:
    if order_frame.empty:
        return
    strict_counts = order_frame.groupby("metric")["strict_order"].sum().reset_index()
    weak_counts = order_frame.groupby("metric")["weak_order"].sum().reset_index()
    merged = strict_counts.merge(weak_counts, on="metric")
    x = range(len(merged))
    width = 0.36
    fig, ax = plt.subplots(figsize=(10, 5))
    ax.bar([item - width / 2 for item in x], merged["strict_order"], width=width, label="Strict")
    ax.bar([item + width / 2 for item in x], merged["weak_order"], width=width, label="Weak")
    ax.set_xticks(list(x))
    ax.set_xticklabels(merged["metric"], rotation=20, ha="right")
    ax.set_ylabel("Benchmarks Passing Order Check")
    ax.set_title("AOIG > MIG > mMIG Order Checks")
    ax.legend()
    fig.tight_layout()
    output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output, dpi=200)
    plt.close(fig)


def write_summary(
    artifact_root: Path,
    raw_rows: List[Dict[str, object]],
    normalized_rows: List[Dict[str, object]],
    ordering_rows: List[Dict[str, object]],
    geomean_rows: List[Dict[str, object]],
) -> None:
    strict_passes = sum(1 for row in ordering_rows if row["strict_order"] is True)
    weak_passes = sum(1 for row in ordering_rows if row["weak_order"] is True)
    total_checks = len(ordering_rows)
    lines = [
        "# Extension Suite Summary",
        "",
        f"- Cases run: {len(raw_rows)}",
        f"- Benchmarks covered: {len({row['benchmark'] for row in raw_rows})}",
        f"- Strict AOIG > MIG > mMIG checks passed: {strict_passes}/{total_checks}",
        f"- Weak AOIG >= MIG >= mMIG checks passed: {weak_passes}/{total_checks}",
        "",
        "Artifacts:",
        f"- Raw metrics: `{artifact_root / 'results' / 'raw_metrics.csv'}`",
        f"- Normalized metrics: `{artifact_root / 'results' / 'normalized_metrics.csv'}`",
        f"- Ordering summary: `{artifact_root / 'results' / 'ordering_summary.csv'}`",
        f"- Geometric means: `{artifact_root / 'results' / 'geomean_summary.csv'}`",
    ]
    geomean_map = {
        (row["family"], row["implementation"]): row for row in geomean_rows
    }
    for implementation in ("mig", "mmig"):
        overall = geomean_map.get(("all", implementation))
        if not overall:
            continue
        lines.extend(
            [
                "",
                f"{implementation.upper()} overall geomean ratios:",
                f"- LUT: {overall['lut_total_ratio_to_aoig_geomean']:.4f}" if overall["lut_total_ratio_to_aoig_geomean"] is not None else "- LUT: n/a",
                f"- Dynamic power: {overall['dynamic_power_w_ratio_to_aoig_geomean']:.4f}" if overall["dynamic_power_w_ratio_to_aoig_geomean"] is not None else "- Dynamic power: n/a",
                f"- Delay: {overall['delay_ns_ratio_to_aoig_geomean']:.4f}" if overall["delay_ns_ratio_to_aoig_geomean"] is not None else "- Delay: n/a",
            ]
        )
    (artifact_root / "summary.md").write_text("\n".join(lines) + "\n")


def main() -> int:
    args = parse_args()
    artifact_root = Path(args.artifact_root).resolve()
    artifact_root.mkdir(parents=True, exist_ok=True)

    cases = filter_cases(load_cases(), args)
    if not cases:
        print("no cases selected", file=sys.stderr)
        return 2

    benchmark_order: Dict[str, int] = {}
    for idx, case in enumerate(cases):
        benchmark_order.setdefault(case.benchmark, idx)

    raw_rows = [run_case(case, args.part, artifact_root, args.reuse) for case in cases]
    normalized_rows = build_normalized(raw_rows)
    ordering_rows = build_ordering_summary(raw_rows)
    geomean_rows = build_geomean_summary(normalized_rows)

    results_dir = artifact_root / "results"
    tables_dir = artifact_root / "tables"
    plots_dir = artifact_root / "plots"

    write_csv(results_dir / "raw_metrics.csv", raw_rows)
    write_csv(results_dir / "normalized_metrics.csv", normalized_rows)
    write_csv(results_dir / "ordering_summary.csv", ordering_rows)
    write_csv(results_dir / "geomean_summary.csv", geomean_rows)

    write_markdown(
        tables_dir / "raw_metrics.md",
        raw_rows,
        ["benchmark", "family", "implementation", "gates", "inv", "lut_total", "dynamic_power_w", "delay_ns"],
        "Raw Metrics",
    )
    write_markdown(
        tables_dir / "normalized_metrics.md",
        normalized_rows,
        ["benchmark", "family", "implementation", "gates_ratio_to_aoig", "inv_ratio_to_aoig", "lut_total_ratio_to_aoig", "dynamic_power_w_ratio_to_aoig", "delay_ns_ratio_to_aoig"],
        "Normalized Metrics",
    )
    write_markdown(
        tables_dir / "ordering_summary.md",
        ordering_rows,
        ["benchmark", "family", "metric", "aoig", "mig", "mmig", "strict_order", "weak_order"],
        "Ordering Summary",
    )
    write_markdown(
        tables_dir / "geomean_summary.md",
        geomean_rows,
        ["family", "implementation", "gates_ratio_to_aoig_geomean", "inv_ratio_to_aoig_geomean", "lut_total_ratio_to_aoig_geomean", "dynamic_power_w_ratio_to_aoig_geomean", "delay_ns_ratio_to_aoig_geomean"],
        "Geometric Means",
    )

    raw_frame = make_ordered_frame(raw_rows, benchmark_order)
    normalized_frame = make_ordered_frame(normalized_rows, benchmark_order)
    order_frame = pd.DataFrame(ordering_rows)
    geomean_frame = pd.DataFrame(geomean_rows)

    plot_ratio(normalized_frame, "lut_total", plots_dir / "lut_ratio_all.png", "Normalized LUT Ratios")
    plot_ratio(normalized_frame, "dynamic_power_w", plots_dir / "dynamic_power_ratio_all.png", "Normalized Dynamic Power Ratios")
    plot_ratio(normalized_frame, "delay_ns", plots_dir / "delay_ratio_all.png", "Normalized Delay Ratios")
    plot_raw_metric(raw_frame, "inv", plots_dir / "inverter_counts_all.png", "Structural Inverter Counts")
    plot_raw_metric(raw_frame, "gates", plots_dir / "gate_counts_all.png", "Structural Gate Counts")
    plot_geomean(geomean_frame, plots_dir / "geomean_summary.png")
    plot_order_passes(order_frame, plots_dir / "order_pass_summary.png")

    write_summary(artifact_root, raw_rows, normalized_rows, ordering_rows, geomean_rows)
    print(f"[done] wrote artifacts under {artifact_root}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
