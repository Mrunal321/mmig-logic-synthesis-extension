# ISVLSI 2025 Reproduction Attempt

Notes:
- `LUT` is parsed from `synth_utilization.rpt`.
- `Delay(ns)` is the maximum input-to-output `Data Path Delay` from `timing_paths.rpt`.
- `Gates` is the structural primitive-instance count in the normalized local Verilog, so it does not exactly match the paper's gate-count methodology.

| Benchmark | Impl | Gates | Paper Gates | LUT | Paper LUT | INV | Paper INV | Delay(ns) | Paper Delay(ns) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| rca8 | aoig | 104 | 139 | 97 | 104 | 32 | 32 | 18.996 | 10.807 |
| rca8 | mig | 72 | 139 | 68 | 104 | 16 | 32 | 16.242 | 10.754 |
| rca8 | mmig | 56 | 91 | 51 | 56 | 0 | 0 | 14.883 | 10.002 |
| rca16 | aoig | 208 | 275 | 201 | 208 | 64 | 64 | 28.658 | 19.548 |
| rca16 | mig | 144 | 275 | 140 | 208 | 32 | 64 | 27.743 | 19.559 |
| rca16 | mmig | 112 | 179 | 107 | 112 | 0 | 0 | 25.048 | 10.085 |
| marx2 | aoig | 288 | 332 | 274 | 264 | 96 | 92 | 21.223 | 8.46 |
| marx2 | mig | 224 | 332 | 216 | 264 | 64 | 92 | 19.606 | 8.219 |
| marx2 | mmig | 176 | 230 | 166 | 166 | 16 | 16 | 18.868 | 7.6 |
| speckey | aoig | 288 | 342 | 281 | 278 | 96 | 94 | 31.245 | 8.436 |
| speckey | mig | 224 | 342 | 220 | 278 | 64 | 94 | 31.133 | 8.376 |
| speckey | mmig | 176 | 235 | 171 | 171 | 16 | 16 | 31.162 | 8.071 |
