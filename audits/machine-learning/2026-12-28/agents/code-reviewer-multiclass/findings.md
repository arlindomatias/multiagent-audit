[COD-201] Agent: code-reviewer-multiclass | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: multiclass_cancer_classification; scripts/expression_classification
Location: scripts/expression_classification/evaluate.py:56-63; predict.py:21-35; generate_figures.py:57-65
Description: The test stage verifies no frozen input. `evaluate.py` copies `manifest_sha256` and `preprocessing_sha256` from `config.yaml` into the test record. It never hashes the files it used. It does not compare model digests with the validation record. `reducer_hashes` and `scaler_sha256` are written by `train.py` and read by nothing. The reduction `model_sha256` covers only the classifier, not the reducer or scaler. A record can therefore certify inputs that did not produce its numbers.
Evidence: `checks/evaluate_unverified.sh`. On a copy, the 121 test IDs were replaced by training IDs. `evaluate.py` exited 0 with macro F1 1.000 for both models. The record still reported the frozen digest 2b31dea1, while the file hashed to d5da8600. `grep -rn "reducer_hashes\|scaler_sha256" scripts/expression_classification` shows writes only. Current released records are consistent: validation record and model digests match.
Recommendation: In `evaluate.py`, hash the manifest and bundle against `config["frozen"]`. Compare every artifact digest with the validation record. Write measured digests.

[COD-202] Agent: code-reviewer-multiclass | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: multiclass_cancer_classification
Location: multiclass_cancer_classification/Snakefile:25-35, used at :88-160
Description: `MODULES` is one list shared by split, preprocess, train, evaluate, tables and figures. It includes `figures.py`. Any content change to a plot helper reruns the split, retrains all six models and scores the test set again. The autoencoder result can then change (COD-203), and the report prose stays fixed (COD-204).
Evidence: `checks/rerun_scope.sh`. On a copy, one comment appended to `figures.py` plans 12 jobs: split, preprocess, 3 train, 3 evaluate, tables, figures, report, all.
Recommendation: Give each rule only the modules its script imports. At least drop `figures.py` from all rules except `figures`.
Related: COD-203, COD-204

[COD-203] Agent: code-reviewer-multiclass | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/training.py:88-124; Snakefile:101-118 (no thread setting); report.py:311-316; README.md "Status"
Description: The autoencoder depends on the number of CPUs TensorFlow can see. With a fixed CPU set it repeated exactly. With another CPU set it gave a different encoder and another stopping epoch. Nothing pins or records the thread count. The documents call it "not deterministic" and give no cause. `enable_op_determinism` alone does not remove the dependence.
Evidence: `checks/cpu_dependence.sh`, on real training data. 8 CPUs: epoch 31, codes b0ec3e9d, identical to the released encoder, repeated 3 times, also with OMP_NUM_THREADS 1 and 4. 2 CPUs: epoch 30, codes 49f580f5, repeated 3 times. 1 CPU: epoch 31, codes 1251b2bb. 4 CPUs: epoch 30, codes fd458138. Confidence is Low that this explains the earlier epochs 36 and 34: their conditions were not recorded. The effect on test metrics was not measured.
Recommendation: Set `tf.config.threading` intra and inter op threads to a fixed value before training, record it in the metadata, and correct the wording. This changes released values, so it needs the owner's decision.
Related: COD-202

[COD-204] Agent: code-reviewer-multiclass | Severity: Medium | Confidence: High
Category: bug
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/report.py:80-83, 123-137, 165-167, 177-184, 223-228, 283-317
Description: Result statements are literal prose beside interpolated numbers. Examples: every candidate reached 1.000; selected `C` = 0.01 and rate 0.001; MLP missed one sample and logistic two; the lower bound touches zero; four SVM and six forest candidates tied; every model exceeds 0.97; autoencoder runs and error. A rerun updates the tables but not these sentences. All checked statements match the current tables.
Evidence: Read `report.py` at the lines above. `results/primary_contrast.tsv` has ci_lower 0.0 and `validation_candidates.tsv` supports the tie counts today.
Recommendation: Derive these values and conditions from the tables, or assert them before rendering.
Related: COD-202, COD-101

[COD-205] Agent: code-reviewer-multiclass | Severity: Low | Confidence: High
Category: bug
Projects affected: multiclass_cancer_classification
Location: multiclass_cancer_classification/tests/test_preprocessing.py:46-66; tests/test_integration.py:22-33; no tests for the entry points
Description: The leakage tests fit on a training frame, then call `transform` on other data. `transform` cannot change fitted statistics, so they cannot fail for leakage. No test runs `fit_preprocessing.py`, `train.py`, `evaluate.py`, `predict.py` or `export_tables.py`. Only the digest gate protects the partition choice at run time.
Evidence: `checks/test_mutation.sh`. With `preprocessor.fit(features)`, fitted on all samples, 114 tests pass.
Recommendation: One synthetic end-to-end test that runs `fit_preprocessing.py` and alters test rows.

[COD-206] Agent: code-reviewer-multiclass | Severity: Low | Confidence: High
Category: bug
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/training.py (four `except Exception` blocks in `train_*_candidates`); train.py:183-187
Description: A candidate that raises is recorded as `failed` and selection continues. All validation scores tie at 1.000. A transient failure of the first candidate would silently select the next one. The run succeeds and the log does not mention the failure. The report would still state the old choice (COD-204). No candidate failed in the released records.
Evidence: Code at the location. `reports/*_validation.json`: all 27 candidates `ok`.
Recommendation: Stop when any candidate of a frozen grid fails.

[COD-207] Agent: code-reviewer-multiclass | Severity: Low | Confidence: High
Category: bug
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/make_splits.py:38-52; fit_preprocessing.py:33-41
Description: Both scripts write the output first and compare its digest afterwards. Snakemake deletes the outputs of a failed job. A digest mismatch therefore removes the git-tracked `data/split_manifest.json` or the frozen bundle, instead of preserving it.
Evidence: Code order at the location. Deletion is Snakemake default behavior and was not executed here.
Recommendation: Write to a temporary file, check, then rename. Or mark the outputs `protected` or `ancient` as appropriate.

[COD-208] Agent: code-reviewer-multiclass | Severity: Low | Confidence: High
Category: docs
Projects affected: scripts/expression_classification
Location: data.py:15; training.py `SEED = 42`; models.py:14,19,32; preprocessing.py `PCAReducer.fit`; report.py:368; README.md "Layout"
Description: README says the modules contain nothing specific to this dataset. Class names are fixed in `CLASS_ORDER` and in `report.py`, and `config.yaml` classes must equal them. `split.seed` controls only the split. Every training seed is a literal 42. The report prose is wholly dataset specific.
Evidence: Lines above; `config_map.md`.
Recommendation: Correct the README sentence.

[COD-209] Agent: code-reviewer-multiclass | Severity: Low | Confidence: High
Category: bug
Projects affected: scripts/expression_classification
Location: predict.py:21-60; training.py `AutoencoderReducer.load`, `load_model`; figures.py:337 `plot_learning_curve`
Description: The tests exercise `load_model` and `AutoencoderReducer.load`. The pipeline uses neither. `predict.py` reloads with its own code and skips the input column and class order checks. `plot_learning_curve` is never called, hardcodes `C` = 0.01 and samples without stratification.
Evidence: `grep -rnE "load_model|AutoencoderReducer\.load|plot_learning_curve" scripts/expression_classification`.
Recommendation: Use the tested loaders in `predict.py`. Remove the unused function.

## Checks that found no problem

- Leakage: `fit_preprocessing.py:31-34` fits on the manifest training IDs only. Variance ranking and `StandardScaler` share that fit. Every later stage calls `transform`, which rejects changed column sets or order.
- PCA, autoencoder and reduced-space scalers are fitted on training rows only (`train.py:128-156`).
- Test partition: no path into selection, early stopping, feature selection or thresholds. Labels are loaded in memory by `train.py` but only train and validation are used.
- Early stopping: MLP uses outer validation; autoencoder uses an internal 10 per cent of training.
- Tie-break: strict `score > best_score` in grid order. First listed wins. Deterministic, and documented in `config.yaml` and the three protocols. Logistic "smaller C" holds because the grid ascends.
- Alignment: labels are reordered by `features.index` (`data.py`); partitions use `.loc` by ID; duplicates and empty IDs rejected. Split sizes 560, 120, 121.
- Claimed input checks (IDs, shape, classes, finiteness, checksums, duplicate profiles) exist in code.
- Released `validation_record_sha256` and `model_sha256` values match the files on disk.
- `documentation`, `environments` and `tables` lists in `config/report.yaml` all appear in the Snakefile.
- Unedited copy dry-run with `--rerun-triggers mtime input code params`: nothing to be done.

## Not checked

- No pipeline run. MLP, SVM and forest were not retrained.
- Effect of CPU count on the MLP and on any test metric.
- `scripts/html_report.py` beyond `Report.figure`; it is shared and reviewed for BBB (COD-102).
- Bootstrap validity, figure appearance and raw data content.
- Software environment rerun trigger with `--use-conda` on the copy: the environments were not copied.

## Hand-offs

- `statistics-reviewer-multiclass`: read `analysis_logic.md`. All 27 candidates except the three RBF SVMs tie at validation macro F1 1.000. The bootstrap resamples test samples within class with fixed predictions; ci_lower is exactly 0.0 from one discordant sample.
- `reproducibility-checker`: see COD-203 before judging autoencoder reruns. Please test whether the MLP also depends on the CPU count.
- `data-auditor`: no new question.
- `figure-reviewer-multiclass`: only some figures get a code button, because `generate_figures.py` names one block per loop (`logistic_confusion`, `per_class_f1`, `probability_histogram_BRCA`).
