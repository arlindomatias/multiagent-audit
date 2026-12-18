# code-reviewer: code and pipeline (COD)

Besides `findings.md`, write:
- `analysis_logic.md`: what the code **actually does**, step by step (filters, model, contrasts, thresholds,
  background sets, ranking), noting each difference from the README and report. The statistics-reviewer depends on it.
- `config_map.md`: config key → code that reads it → effect. Flag unread keys and hard-coded values.

Check:
- Sign and direction of contrasts, reference levels, joins that drop or duplicate rows, sorting before matching
  by position, duplicated rows or edges, NA handling, edge cases with empty results.
- The same rule (for example the significance criterion) applied identically in scripts, figures and report.
- Optional outputs never deleted: can a report embed a figure from an earlier run?
- Does changing the config or a sourced helper rerun the right steps? Test with a dry-run on a copy.
- Does the seed in the config really control each random step?
- Errors swallowed by `try`/`tryCatch`, warnings in `logs/`.
- Scripts copied from other repositories: which known bugs came with them?
