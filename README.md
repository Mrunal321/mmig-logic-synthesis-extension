# mMIG-Vivado-results-reproduction (ISVLSI-Extension)-2026

Use `scripts/import_old_zip_sources.sh` to import the HDL from the old Vivado zip and rebuild the organized source tree.

Generated layout:

- `raw_zip_import/`
- `implementations/aoig/`
- `implementations/mig/`
- `implementations/mmig/`
- `reference/ascon/`

`raw_zip_import/` keeps the original extracted Verilog files from the zip.

`implementations/` contains normalized, implementation-specific folders so the AOIG, MIG, and mMIG versions can be read without digging through commented code blocks in the original project files.

## Extension Suite

Use `scripts/run_extension_paper.sh` to regenerate the extension benchmarks, run Vivado, and write paper artifacts.

Examples:

- Full suite:
  `./scripts/run_extension_paper.sh`
- Small validation run:
  `./scripts/run_extension_paper.sh --smoke`
- Targeted subset:
  `./scripts/run_extension_paper.sh --benchmarks rca_32,ascon_sbox`

Generated RTL is written to `generated/extension_suite/`.

Paper artifacts are written to `artifacts/paper_extension/` by default and include:

- `results/*.csv`
- `tables/*.md`
- `plots/*.png`
- `runs/<benchmark>/<implementation>/` Vivado reports
