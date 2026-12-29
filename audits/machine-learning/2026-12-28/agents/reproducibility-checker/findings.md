[REP-001] Agent: reproducibility-checker | Severity: Medium | Confidence: High
Category: docs
Projects affected: multiclass_cancer_classification
Location: reports/initial_training.md:6-8,35-40; initial_comparison.md:6-7; extension_training.md:5-6,37; extension_comparison.md:6-7; reduction_training.md:5-6,18; reduction_comparison.md:7-8
Description: The training and comparison records describe the run before the rerun. They are linked from the README and listed in the published report. Their result and model digests match no current file. Their `../results/*.json` and `../artifacts/*_2b31dea12a71/` paths do not exist. initial_training.md gives TensorFlow 2.22.1 and Keras 3.16.0, against 2.21.0 and 3.15.1 now. reduction_training.md gives 36 autoencoder epochs, the current model has 31. A reader who tries to verify the published results this way fails. The test metrics quoted still match the tables, except that the epoch count belongs to an earlier autoencoder run.
Evidence: `checks/stale_records.sh`. Not found: initial record ee24d1a4, logistic 1aa65704, MLP 7425b8a6, SVM 68908acb, extension record ac0c6c90, reduction record 653a2aee, result digests a7049462, 74d13af4, 5d435520. Only the forest digest 03a883d0 still matches. `reduction_validation.json` has `"selected_epoch": 31`.
Recommendation: Add one dated note to each record saying it describes the first run, with a pointer to the current `reports/*.json`. Do not edit the frozen protocols.
Related: DAT-004 (same problem in preprocessing.md and data_validation.md)

[REP-002] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: docs
Projects affected: brca_tumor_normal_classification, scripts/classification
Location: brca_tumor_normal_classification/README.md (Usage); brca Snakefile:6-9; scripts/classification/README.md "Starting a new project" step 4; README.md "Running"
Description: The commands as written fail for a new user. They never set `DATA`, and the workflow reads `os.environ["DATA"]` while parsing. Even the dry-run stops with a bare KeyError. The READMEs mention `$DATA` in prose only. The multiclass README does include the export.
Evidence: `env -u DATA snakemake -n` gives `KeyError ... workflow.smk, line 22: 'DATA'` (`checks/dryrun.sh`).
Recommendation: Add `export DATA=/path/to/datasets` to the three command blocks.

[REP-003] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Projects affected: brca_tumor_normal_classification, multiclass_cancer_classification
Location: README.md "Running"; both project READMEs
Description: The instructions activate `genomic-variants`, an environment the repository does not define. The Snakemake version is given only as "Snakemake 9". The multiclass README then asks for `python -m pytest -q` without saying how to create or activate the environment that has TensorFlow.
Evidence: `grep -rn genomic-variants --include=*.yaml .` finds nothing. `genomic-variants/bin/python -c "import tensorflow"` raises ModuleNotFoundError. The tests pass with the `multiclass-cancer` interpreter.
Recommendation: State the Snakemake version used (9.24.0) and how to install it. Before the test command add `conda env create -f envs/multiclass-cancer.yaml` and `conda activate multiclass-cancer`.

[REP-004] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Projects affected: multiclass_cancer_classification
Location: multiclass_cancer_classification/Snakefile, rules split, preprocess, train, evaluate, figures
Description: `data.csv` and `labels.csv` are not rule inputs. Snakemake does not check that they exist or notice that they changed. A clean clone without `DATA` passes the dry-run and fails only when a job runs. The checksum gate inside `load_dataset` still protects the results when a job does run.
Evidence: `env -u DATA snakemake -n` on a fresh clone plans 12 jobs with no error. The Snakefile mentions DATA only in comments.
Recommendation: Declare the two raw files as inputs of `split`.

## Checks that found no problem
- Dry-runs, default triggers and `--rerun-triggers mtime`: "Nothing to be done" in both projects (`checks/dryrun.sh`). A dry-run from another path without `--conda-prefix` shows false "software environment changed" jobs, because the env hash includes its location.
- Fresh clone: plans a full rebuild of 23 (brca) and 12 (multiclass) jobs, with no missing rule or input.
- Every file in results/ and plots/ of both projects is a declared rule output.
- Locks: the pipeline environments under `.snakemake/conda` match the pins exactly (brca ml and report; multiclass model and report). The named `report` and `multiclass-cancer` environments match too. No pypi package in any. Multiclass pin has 168 packages, including TensorFlow 2.21.0 and Keras 3.15.1. Validation JSON versions agree. The named env `ml` on this machine is unrelated to the pipeline and was not compared further. Stale older env folders remain under `.snakemake/conda` and are unused.
- Digest gates: split manifest 2b31dea1 and preprocessing bundle d7759b9b match config.yaml. Both raw checksums verify. All `report_inputs.tsv` digests match the current files.
- Seeds: brca sets `seed: 33` in every stochastic script; multiclass fixes 42.
- Tests: 114 passed with `DATA` set and unset.
- Report numbers: all decimals with 3 or more places in both reports occur in the tables (`checks/report_numbers.py`; see report_vs_tables.md).
- No home or mount paths in tracked files of either project or in the reports. No broken relative links.
- `check_structure.py`: the brca and multiclass differences are all accepted decisions or documented folders. "no rule writes reports/report.html" is a false positive, the rule is in the included workflow. No finding raised.
- Already reported by others and confirmed here: COD-006 (sessionInfo.txt has no glmnet, e1071, pamr or xgboost; the versions are recoverable only from the pin).

## Not checked
- No pipeline run and no environment solve. Whether the pins still install, and whether a rebuild on another machine reproduces brca numbers or the preprocessing byte digest, is untested.
- The preprocessing gate hashes joblib bytes. Its portability across CPUs is unknown.
- brca raw input provenance is DAT-001. BBB_permeability is out of scope.
- Integers and percentages in report prose were not checked automatically. Figure content belongs to the figure reviewers.

## Hand-offs
- code-reviewer-multiclass: `scripts/expression_classification/report.py` writes several results as literal prose (errors per model, epochs, "exceeds 0.97"). They match today's tables but will not follow a rerun.
- data-auditor: REP-001 can be merged with DAT-004.
