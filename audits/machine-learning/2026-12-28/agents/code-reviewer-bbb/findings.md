# code-reviewer-bbb findings

Reviewed by the orchestrator, not by a delegated agent. Three delegated attempts
(`sonnet#medium` twice, `opus#medium` once) were stopped by the model safety classifier with
`[bio]`, a false positive on the subject matter. The review below is therefore partial: it
covers the split, feature, baseline and nested-model path in full, and the later phases only
by reading. See `## Not checked`.

Audited commit `ef955bde1d904796ea959c0ef4ae4d703c019a9d`.

[COD-101] Agent: code-reviewer-bbb | Severity: Medium | Confidence: High
Category: docs
Projects affected: BBB_permeability
Location: scripts/reporting/bbb_report.py:145, :146, :182, :292, :294, :312, :314
Description: Narrative numbers and claims are written as literal prose while the numbers
beside them are read from the tables. `report.md(...)` states "Intervals use 5,000 paired
component resamples", "Fifteen SIDs connected to the sealed holdout", "and four holdout
structures", "The conservative gate cleared zero candidates", "R47 traced 103 upstream
citations, including seven also cited directly" and "The FS05 interval was sensitive to the
bootstrap seed". None of these is derived from the table it describes, so a changed input
leaves the published sentence silently wrong, while the figure in the same paragraph
(`{largest['count']:,}` at line 121) updates. The report is published.
Evidence: `grep -nE "\b(Fifteen|Four|Three|Five) [a-z]" scripts/reporting/bbb_report.py`
returns lines 114, 121, 158, 314; line 121 interpolates from `split_qc.tsv`, the other three
do not. `grep -rn "resample\|n_boot\|bootstrap" BBB_permeability/config.yaml
BBB_permeability/config/*.yaml` returns nothing, so the 5,000 in line 182 is not even
traceable to the config that produced it.
Recommendation: Read each of these from the table or the config the sentence refers to, the
way line 121 already does. Where a value has no table, add it to the one that reports the
surrounding counts.

[COD-102] Agent: code-reviewer-bbb | Severity: Low | Confidence: High
Category: reproducibility
Projects affected: BBB_permeability, and the six other repositories that carry a copy
Location: scripts/html_report.py:373 versus the copies listed in Evidence
Description: Eight copies of `html_report.py` exist across the user's repositories, in four
different versions. The copy in `machine-learning` is the only one, with `omics-analyses`,
that sanitizes the home directory out of the appendix, and the only one that accepts several
session files and an annotation-snapshot table. The published reports of the other five
repositories can still print `/home/<user>` paths. This is the 2026-12-28 fix `8d5246c`
applied to one copy only.
Evidence:
```
find ~/github -name html_report.py -not -path "*/.snakemake/*" | xargs sha256sum | cut -c1-16
```
gives four distinct digests: `d93fdc9ebfda7e08` (machine-learning, omics-analyses, 400 lines),
`79ae1b32072a4246` (microbiome, phylogenetic-analysis, 390), `1e9dd35d2a69bb7a`
(flow-cytometry, brazil-exposome, 392), `62a5b8888257114b` (text-mining, 392),
`29017482a359a465` (giab-variant-pipeline, 389).
`grep -c expanduser` returns 1 in machine-learning and 0 in the five older copies.
Recommendation: Out of scope for this repository, which holds the newest copy. Raised so the
owner knows the other published reports were not fixed.

[COD-103] Agent: code-reviewer-bbb | Severity: Low | Confidence: High
Category: method
Projects affected: BBB_permeability
Location: scripts/modeling/make_splits.py:156-167
Description: The held-out partition is not a random grouped split. `allocate` generates five
scaffold-grouped candidate splits with `StratifiedGroupKFold` and keeps the one whose class
counts deviate least from the 20 per cent target, using the labels. This is a legitimate
refinement of stratification and is documented in `reports/validation.md:29`, but it means the
holdout is the most class-balanced of five candidates, not an unbiased draw. The optimism it
can introduce is small and the partition is still group-disjoint, so this is recorded for the
statistics reviewer rather than reported as a defect.
Evidence: make_splits.py:161-165, `deviation` is a function of `y[candidate[1]]` only.
`config/validation.yaml` sets `holdout_fraction: 0.20`, `holdout_seed: 42`.
Recommendation: None required. State in the report that the holdout was chosen for class
balance among five grouped candidates.

[COD-104] Agent: code-reviewer-bbb | Severity: Low | Confidence: High
Category: method
Projects affected: BBB_permeability
Location: results/split_qc.tsv, `holdout / overlap / shared_keys / reference_token`
Description: Development and holdout are disjoint on every structural key, but they share 49
of the 50 literature reference tokens. The two partitions therefore come from the same
publications, so the holdout tests generalisation to new structures and not to new sources.
The report does say how many tokens are shared (`bbb_report.py:122`), so this is disclosed,
not hidden.
Evidence: `awk -F'\t' '$1=="holdout" && $5=="reference_token"' BBB_permeability/results/split_qc.tsv`
gives count 49, denominator 50. The structural rows of the same block are all 0.
Recommendation: None. Noted for `statistics-reviewer-bbb`, who should not describe the
holdout as an independent external set.

## Checks that found no problem

- **Leakage, split generation.** `make_splits.py` builds the groups before allocating. Exact
  duplicate feature vectors for all four representations (`vector_groups`, line 125), related
  forms and Bemis-Murcko scaffolds are merged into connected components (`connected_components`,
  lines 130-146, union-find with path halving) before `StratifiedGroupKFold`. `audit` (lines
  176-237) raises on any shared structural key between any two partitions, and on any CV fold
  set that does not partition the development rows. The only tolerated sharing is
  `scaffold_id` in the secondary random design, which is deliberate.
- **Leakage, scaling.** Every estimator scales inside the fold.
  `fit_baselines.predict_fold` (lines 96-125) fits `StandardScaler` on `features[~validation]`
  and only transforms the validation rows. `nested_models._pipeline` (lines 71-94) puts the
  `StandardScaler` in a `ColumnTransformer` inside the `Pipeline`, so every
  `RandomizedSearchCV` fit refits it. Only the continuous descriptor columns are scaled; the
  fingerprint columns pass through, and `read_features` (lines 84-92) asserts the binary
  columns really are binary and that the scaling column list stays inside the descriptor block.
- **Leakage, calibration.** `_GroupedClassifier.fit` (nested_models.py:47-60) builds its own
  group-disjoint CV with `_grouped_folds` and passes it to `CalibratedClassifierCV(...,
  ensemble=False)`, so each calibration score comes from a pipeline fitted without that row's
  scaffold component, preprocessing included. `_grouped_folds` (lines 22-35) re-checks group
  disjointness, both classes on each side, and that the validation folds partition the rows.
- **Leakage, nested CV.** `evaluate_nested.run` (lines 97-106) calls `fit_outer` with
  `X[~test], y[~test], groups[~test]` and then predicts `X[test]` with the returned estimator.
  The outer validation rows never reach a fit. Line 52 additionally raises if a scaffold
  component crosses the frozen outer folds.
- **Leakage, feature computation.** `compute_feature_matrices.py` computes RDKit descriptors
  and fingerprints per row, independently of any other row, so computing them before the split
  cannot leak.
- **Holdout is sealed.** No rule evaluates it. `freeze_binary.py` fits the final procedure
  from `development.tsv` only (line 57, `read_development`), and `bbb_report.py:347` and
  `:445` state that no prediction file or holdout manifest is opened and that phase 7 needs
  separate approval. Grep for `holdout` across `scripts/modeling/` returns only split
  generation, the eligibility audit and the report text.
- **Search space cannot override fixed settings.** nested_models.py:159 raises if the grid
  contains `n_jobs`, `n_estimators`, `device`, `probability`, `random_state` or `max_iter`.
  Line 162 raises if the grid has fewer combinations than the requested draws, and
  `n_iter=len(candidates)` at line 174 makes the "randomized" search exhaustive over the
  sampled hyperparameter sets crossed with the eligible calibrations, so every calibration is
  compared on identical hyperparameters.
- **SVM probabilities.** `SVC` is built without `probability=True` (nested_models.py:84-86)
  and `_calibration_options` (line 98) refuses `uncalibrated` for it, so libsvm's internal
  Platt scaling, which is not group-aware, is never used.
- **Failures are not swallowed.** Every `except` in the scoped modules re-raises or returns an
  explicit failure status: `phase2_io.py:30` logs and re-raises, `morgan_environments.py:294`
  and `audit_retention.py:263` the same, `baseline_tracking.py:276` converts to `RuntimeError`,
  `calibration_metrics.py:70` returns `"numerical_failure"` as a recorded status, and
  `compare_regression.py:41` raises on an unexpected `logBB` qualifier rather than dropping it.
  `fit_baselines.predict_fold` turns `ConvergenceWarning` into an error and raises if the
  solver reaches `max_iter`.
- **Digest gates.** `fit_baselines.read_development` (line 44), `evaluate_nested.load_inputs`
  (lines 38-47) and `make_splits.run` (line 258, re-hashing every input after generation) all
  compare against the digests frozen in the config and raise on a mismatch, so a changed input
  stops the rule instead of producing a new number quietly.
- **Determinism.** Seeds come from the config: `holdout_seed: 42`, `scaffold_seed: 43`,
  `cv_folds: 5`. `evaluate_nested.py:99` derives a per-outer-fold seed as `seed + fold`, which
  is deliberate and recorded in MLflow. All BLAS pools are pinned to one thread
  (`threadpool_limits(limits=1)`), and `OMP/OPENBLAS/MKL_NUM_THREADS` are set to 1 before
  importing numpy in `evaluate_nested.py:11-12`.

## Not checked

- `BBB_permeability/Snakefile` was read only at the level of its rule graph and the
  `evaluate_nested` / `compare_nested` rules. The other 38 rules, their `frozen_paths` gating
  and the `onstart` guard were not read line by line.
- The later phases were not reviewed: `fit_expansion.py`, `compare_expansion.py`,
  `applicability_*.py`, `abstention_*.py`, `asymmetric_*.py`, `interpretation.py`,
  `linear_attribution.py`, `morgan_environments.py`, `nonlinear_replay.py`,
  `nonlinear_summary.py`, `shortlist.py`, `maccs_dictionary.py`, and the whole of
  `scripts/acquisition/`, `scripts/curation/` and `scripts/mlops/` beyond the greps above.
- No dry-run was executed in this session.
- Agreement between the code and each of the 25 protocol documents in
  `BBB_permeability/reports/` was spot-checked only where a finding above needed it.

## Hand-offs

- `statistics-reviewer-bbb`: the pipeline you are reading reports **development
  cross-validation only**. The 20 per cent holdout has never been scored; no rule reads it.
  Every metric in the report is pooled out-of-fold over five scaffold-grouped folds of the
  development partition. Model and calibration selection happens in three grouped inner folds
  by mean Brier loss, inside each outer fold, so the nested estimates are not optimistic from
  selection. Two caveats for your reading: COD-103, the holdout was picked for class balance
  among five candidates; and COD-104, development and holdout share 49 of 50 reference tokens,
  so the holdout is not an external set.
- `figure-reviewer-bbb`: COD-101 lists prose numbers in the report generator that no table
  supports. Check whether the figure captions repeat any of them.
- `reproducibility-checker`: the digest gates listed above mean a dry-run cannot detect a
  changed input; only a real run can. Confirm the frozen digests in
  `BBB_permeability/config.yaml` still match the files under
  `$DATA/BBB_permeability/phase2-2026-12-18-v1/`.
- `data-auditor`: BBB_permeability data was not audited by you either, for the same classifier
  reason. It remains uncovered by this audit.
