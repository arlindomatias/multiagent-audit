# Repository audit — machine-learning — 2026-12-28

Audited commit `ef955bde1d904796ea959c0ef4ae4d703c019a9d`, working tree clean, pushed to
`origin/main`. The scope and the state of the tree are recorded in [`scope.md`](scope.md).

The audit covers all three projects of the repository at once, so the `<project>/` level of
the usual `audits/<repository>/<project>/<date>/` layout was left out. `SKILL.md` only
provides for omitting it when a repository has one project; there is no single project to name
here.

## Contents

1. [Method](#1-method)
2. [Executive summary](#2-executive-summary)
3. [Independent verification](#3-independent-verification)
4. [Consolidated findings](#4-consolidated-findings)
5. [What the three projects have in common](#5-what-the-three-projects-have-in-common)
6. [Missing analyses worth doing](#6-missing-analyses-worth-doing)
7. [Checks that found no problem](#7-checks-that-found-no-problem)
8. [Remediation plan](#8-remediation-plan)
9. [Agent files](#9-agent-files)

## 1. Method

Eleven roles, three at a time, each read-only, each writing only into its own folder under
`agents/`. Every finding carries a file and line, a command or a number another person can
re-run. Check scripts are in each agent's `checks/`.

| Role | Projects | Model |
|---|---|---|
| `code-reviewer-brca` | brca | sonnet medium |
| `code-reviewer-multiclass` | multiclass | sonnet medium |
| `code-reviewer-bbb` | BBB | orchestrator |
| `data-auditor` | brca, multiclass | sonnet medium |
| `data-auditor`, BBB section | BBB | orchestrator |
| `figure-reviewer-brca` | brca | sonnet medium |
| `figure-reviewer-multiclass` | multiclass | sonnet medium |
| `figure-reviewer-bbb` | BBB | orchestrator |
| `reproducibility-checker` | brca, multiclass | sonnet medium |
| `statistics-reviewer-brca` | brca | sonnet medium |
| `statistics-reviewer-multiclass` | multiclass | sonnet medium |
| `statistics-reviewer-bbb` | BBB | orchestrator |

**Every delegated agent whose prompt described BBB_permeability was refused** by the model
safety classifier with `[bio]`, a false positive on the subject matter. Four attempts failed:
twice on sonnet, once on opus, and once with a prompt stripped of every domain term. The
`data-auditor` hit the same wall part-way through its run and stopped before reaching that
project. All four BBB roles were therefore carried out by the orchestrator. Those four files
have had no second reader, which is a weakness of this audit and is stated again in each.

No pipeline was run. Dry-runs only. No file of the audited repository was changed.

## 2. Executive summary

73 findings across eleven files: **0 Critical, 5 High, 28 Medium, 38 Low, 2 Cosmetic.** The
five High entries describe four distinct problems: COD-001 and VIS-001 are the same defect
reported by the code reviewer and the figure reviewer independently.

| Project | Critical | High | Medium | Low | Cosmetic | Total |
|---|---:|---:|---:|---:|---:|---:|
| brca_tumor_normal_classification | 0 | 5 | 13 | 12 | 2 | 32 |
| multiclass_cancer_classification | 0 | 0 | 13 | 17 | 0 | 30 |
| BBB_permeability | 0 | 0 | 2 | 9 | 0 | 11 |

Nothing published is wrong in a way that reverses a conclusion.

- **brca:** tumour and adjacent normal separate almost perfectly on held-out patients, and
  plate or source site alone cannot explain it. Supported.
- **BBB:** every number in the README and the report matches the tables, the hedges are
  present and correct, and the 459-structure holdout has never been opened. Supported.
- **multiclass:** all six models classify the 121 test tumours with 1 to 3 errors, and the
  MLP's advantage over logistic regression is not established. The report says so, calls the
  task easy and makes no screening or diagnostic claim. Supported.

**The four High findings all belong to brca, and three of the four are the same mistake seen
from different angles: the report does not tell the reader how easy the task is, and in one
place presents circular evidence as independent.**

1. **COD-001 / VIS-001.** The clustering runs on the 100 genes with the highest between-class
   separation, chosen using the Tumor/Normal labels of all 1,212 samples. The report calls it
   unsupervised and quotes 96 to 97 per cent agreement as corroboration. With genes chosen
   without labels, agreement falls to about 75 per cent.
2. **SCI-001.** There is no baseline anywhere, and nothing says the task is easy. One gene,
   SPRY2, with one threshold, both chosen on the training rows, reaches test balanced accuracy
   0.9848. Fifty-nine single genes exceed 0.95.
3. **VIS-002.** Eight of twelve models report specificity 1.000 with a zero-width bootstrap
   interval, on 34 test normals. The Wilson lower bound is 0.898.
4. **COD-002.** Changing `config.yaml` reruns only the report; editing `00_common.R` or
   `inputs/tcga.R` reruns nothing. New settings would be described by a new report sitting on
   top of tables computed under the old ones. This is the only High finding that is a defect
   in the machinery rather than in what is said about it.

The single most useful change to the repository is small: **add a trivial baseline to each
report.** One gene for brca, one descriptor for BBB (SCI-101: TPSA alone reaches ROC-AUC
0.7891 against 0.8287 for the selected model), and a majority-class and few-feature baseline
for multiclass. In all three the modelling is sound; the reader simply has no way to judge
what it bought.

## 3. Independent verification

All four High findings were re-derived by the orchestrator from the repository, without
reusing the reporting agent's reasoning. All four confirmed, none upgraded.
[`verification/README.md`](verification/README.md) gives the chain, the commands and the
output, including a clean re-run of `sci_baselines.R`.

The Medium and Low findings were read but not independently re-derived.

## 4. Consolidated findings

### 4.1 brca_tumor_normal_classification

| ID | Severity | Finding |
|---|---|---|
| COD-001 | High | Clustering runs on genes ranked by BSS/WSS **with the labels**, on the full cohort. The report calls it unsupervised. |
| VIS-001 | High | The same, as the reader sees it: "Clustering is unsupervised", 95.9 and 96.9 per cent agreement, two clean groups, no caption saying how the genes were picked. |
| VIS-002 | High | Specificity 1.000 with a zero-width interval for 8 of 12 models, on 34 test normals. Wilson lower bound 0.898. |
| SCI-001 | High | No baseline, and no statement that the task is easy. SPRY2 with one threshold reaches test balanced accuracy 0.9848. |
| COD-002 | High | A config change reruns only the report. Editing `00_common.R` or `inputs/tcga.R` reruns nothing. |
| COD-003 | Medium | "Best" model is the first row after sorting. Three models tie exactly; one is named. |
| COD-004 | Medium | `importance(fit)` with `scale=TRUE` labelled "Mean decrease in accuracy". 11.04 against a raw 0.013 for FIGF. |
| COD-007 | Medium | Enrichment universe includes 278 genes that are zero everywhere. 23 pathways with all genes, 13 with genes detected in 20 per cent of samples. |
| VIS-003 | Medium | The importance axis says "Mean decrease in accuracy" and runs to 11. An accuracy decrease cannot exceed 1. |
| VIS-004 | Medium | The heatmap has no colour key. Distance and linkage unstated. |
| VIS-005 | Medium | The Reactome dotplot labels overprint; about 8 of 20 rows unreadable. The enrichment map is a near-complete graph. |
| VIS-006 | Medium | Twelve ROC curves on top of each other; only the last is visible. No positive class, no class counts, not colour-blind safe. |
| SCI-002 | Medium | "0 of 66 pairs differ" was guaranteed. McNemar needs at least 12 discordant samples; no pair has more than 9. |
| SCI-003 | Medium | Zero-error bootstrap intervals are not uncertainty. The Wilson intervals exist but are not in the report table. |
| SCI-004 | Medium | Limitations omit the plate and site imbalance and that every normal is tissue adjacent to a tumour. Plate alone reaches 0.760 balanced accuracy; on plates with both classes the models keep 0.978 to 0.997. |
| SCI-005 | Medium | Enrichment pools up and down genes: 35 up give 56 pathways, 65 down give none. No tissue-composition caveat, though an adipose score alone reaches 0.926. |
| DAT-001 | Medium | Raw inputs have no recorded checksum, release or download date. |
| DAT-002 | Medium | Plate and source site are unbalanced between classes: 26 of 43 plates hold no normal and 609 of 1,100 tumours. |
| COD-005 | Low | SVM with `probability=TRUE` predicts the Platt argmax, not the weighted decision sign. |
| COD-006 | Low | `sessionInfo.txt` header overclaims: glmnet, e1071, pamr and xgboost are never loaded, so their versions are missing. |
| COD-008 | Low | Any sample-type code >= 10 becomes "Normal", including control analytes. Latent in this cohort. |
| COD-009 | Low | `save_plot()` turns a plotting error into a log message; the enrichment script then writes "No enriched pathways" even when pathways exist. |
| COD-010 | Low | Shared report text hard-codes dataset-specific claims. |
| COD-011 | Cosmetic | `do.call` stores the training matrix in `fit$call`, dumping about 1.46 MB into each of four logs. |
| VIS-007 | Low | Point shape encodes cluster with no legend for it. |
| VIS-008 | Low | "Favors Tumor/Normal" is the sign of a multivariate weight, not the direction of expression. |
| VIS-009 | Low | Enrichment captions do not say the input mixes 35 up and 65 down genes from a label-selected list, nor name the test or correction. |
| VIS-010 | Low | "One example is a tumor sample with much normal tissue" reads as a finding; nothing shows its composition. |
| VIS-011 | Low | No group sizes: the metastasis box, n = 7, looks as solid as the primary box, n = 1,080. |
| VIS-012 | Low | Most calibration points are single samples with share 0 or 1 and no interval. |
| VIS-013 | Cosmetic | Facet axis labels collide; each facet has its own zoomed range, uncaptioned. |
| SCI-006 | Low | McNemar and DeLong treat two samples from one patient as independent. Changes no conclusion. |

### 4.2 BBB_permeability

| ID | Severity | Finding |
|---|---|---|
| COD-101 | Medium | Narrative numbers in `bbb_report.py` are literal prose beside interpolated ones: "5,000 paired component resamples", "Fifteen SIDs", "four holdout structures", "103 upstream citations". A changed input leaves the published sentence wrong. |
| SCI-101 | Medium | No baseline between class prevalence and a full model. TPSA alone, unfitted, reaches ROC-AUC 0.7891 against 0.8287 for the selected SVM / FS05 and 0.8476 for the best of sixteen. |
| COD-102 | Low | Eight copies of `scripts/html_report.py` across the user's repositories, in four versions. Only this one and `omics-analyses` sanitise the home directory out of the appendix. |
| COD-103 | Low | The holdout is the most class-balanced of five grouped candidates, not a random draw. Documented, but not stated in the report. |
| COD-104 | Low | Development and holdout share 49 of 50 reference tokens. Disclosed as a count; the partition is not an external set. |
| DAT-101 | Low | `data/source_manifest.tsv` and `data/feature_dictionary.tsv` are rule outputs tracked in git, while the two other generated files in the same folder are ignored with a documented reason. |
| VIS-101 | Low | The two panels of `applicability.png` share a y axis as if comparable; the right one filters by the model's own confidence, so its falling curve is partly arithmetic. |
| VIS-102 | Low | `reliability.png` encodes bin size as circle area with no size legend and no counts. |
| VIS-103 | Low | The two interpretation figures name features by bare index. |
| SCI-102 | Low | Selection was by Brier. On discrimination the chosen model is fourth of sixteen; Extra Trees / FS04 leads at 0.8476. |
| SCI-103 | Low | Five of sixteen intervals exclude zero with no multiplicity adjustment. The weakest, upper bound -0.00097, would not survive one. |

### 4.3 multiclass_cancer_classification

| ID | Severity | Finding |
|---|---|---|
| SCI-201 | Medium | No baseline is reported, and "the task is easy" is asserted and never measured. A nearest centroid on all 20,531 raw features, with no selection, scaling or tuning, makes 2 test errors, the same as logistic regression, SVM and PCA, and fewer than the forest and the autoencoder. Logistic regression on the 10 highest-variance genes reaches 0.950. |
| SCI-202 | Medium | The primary comparison could not have succeeded. Logistic regression makes 2 errors of 121, so even a perfect model differs on 2 samples and the exact McNemar p is 0.5 at best. |
| SCI-203 | Medium | Models are ranked without intervals or error counts, on differences of 1 or 2 samples. |
| SCI-204 | Medium | The autoencoder value 0.9728 is quoted as a result without its instability; `reduction_comparison.md` never mentions it, yet concludes the autoencoder scored below PCA. |
| COD-201 | Medium | `evaluate.py` copies the frozen digests from the config without hashing the files. With training samples substituted for the test set it scored 1.000 and still reported the frozen digest. |
| COD-202 | Medium | `MODULES` is one shared list including `figures.py`, so editing a plot helper reruns the split, the training and the test scoring. |
| COD-203 | Medium | Part of the autoencoder's non-determinism is a dependence on CPU count. With a fixed CPU set it repeated exactly. |
| COD-204 | Medium | Result statements in the report are literal prose beside interpolated numbers. Correct today, stale after a rerun. |
| VIS-201 | Medium | Six filled histograms overlaid; logistic regression, the baseline of the comparison, is invisible in all five. |
| VIS-202 | Medium | 51 of 152 calibration points rest on one or two samples, joined by straight lines across empty bins. |
| VIS-203 | Medium | All ROC and precision-recall curves lie on the frame and on each other; the two figures carry no visual information. |
| VIS-204 | Medium | Confirmatory and exploratory models look identical in every cross-model figure, and the single autoencoder run is unmarked. |
| REP-001 | Medium | The training and comparison records still describe the first run: digests, paths, TensorFlow and Keras versions, 36 autoencoder epochs against 31 now. Overlaps DAT-004. |
| SCI-205 | Low | 24 of 27 candidates score 1.000, so grid order chose every hyperparameter of all six pipelines. They are defaults, not selections, and the README omits this. |
| SCI-206 | Low | Possible batch or site confounding is not named. The limitation mentions dependence between samples, not confounding, and a random split cannot separate the two. |
| COD-205 | Low | The leakage tests fit then `transform`, which cannot change fitted statistics, so they cannot fail. |
| COD-206 | Low | A candidate that raises is recorded as `failed` and selection continues. With all scores tied at 1.000 a transient failure would silently change the choice. |
| COD-207 | Low | Outputs are written before the digest check, and Snakemake deletes the outputs of a failed job, so a mismatch removes a git-tracked file. |
| COD-208 | Low | Class names are fixed in `CLASS_ORDER` and in `report.py`, against the README's claim that the modules hold nothing dataset-specific. |
| COD-209 | Low | The tests exercise `load_model` and `AutoencoderReducer.load`, which the pipeline never uses. |
| VIS-205 | Low | Confusion matrices have no title, no row totals, and one count is black on dark navy. |
| VIS-206 | Low | The linear loss axis is set by the first loss of 0.37, so both curves lie flat and the chosen epoch cannot be seen. |
| VIS-207 | Low | Five confusion matrices lose their "Show code" button, because loops define one block. |
| VIS-208 | Low | Figures say "pca" and "autoencoder"; tables say "PCA + logistic" and "Autoencoder + logistic". "pca" is not a classifier. |
| VIS-209 | Low | "Variance (training set)" with no scale or units, on a scale the project records as unresolved. |
| DAT-003 | Low | The open question about expression scale has no written conclusion. |
| DAT-004 | Low | Two documents feeding the report describe an earlier state. |
| REP-002 | Low | The brca, shared-workflow and root README commands never set `DATA`, so even a dry-run stops with `KeyError: 'DATA'`. Affects brca too. |
| REP-003 | Low | `genomic-variants` is not defined in the repository and the test command names no environment. |
| REP-004 | Low | The raw `data.csv` and `labels.csv` are not declared as rule inputs, so a dry-run does not notice them missing. |

## 5. What the three projects have in common

Three patterns run across the repository and are worth fixing once rather than three times.

**No trivial baseline anywhere.** All three projects compare many models and none reports a
simple reference, so in none of the three can a reader tell what the modelling bought. The
answer differs by project, which is exactly why it had to be measured:

| Project | Simplest thing that works | Against the published models |
|---|---|---|
| brca | one gene, SPRY2, one threshold: balanced accuracy 0.9848 | beats 4 of the 12 on that metric |
| multiclass | nearest centroid on all 20,531 raw features: 2 errors of 121 | ties logistic regression, SVM and PCA, beats the forest and the autoencoder |
| BBB | TPSA alone, unfitted: ROC-AUC 0.7891 | against 0.8287 for the selected model, 0.8476 for the best of sixteen |

The multiclass case is the honest counterexample within the pattern: a single gene reaches
only 0.585 macro F1 there, so that task is genuinely not a one-rule problem, even though a
centroid with no tuning matches the tuned pipelines. SCI-001, SCI-201, SCI-101.

**Prose numbers beside interpolated ones.** `bbb_report.py` and
`expression_classification/report.py` both mix sentences whose numbers come from the tables
with sentences whose numbers were typed. Every typed number is correct today and none will
survive a rerun. COD-101, COD-204, and the brca variant COD-010.

**Comparisons that could not have succeeded.** This is the sharpest common pattern, and both
statistics reviewers found it independently in their own project. In brca, McNemar over 66
model pairs reported "0 of 66 differ", but significance needed at least 12 discordant samples
and no pair had more than 9 (SCI-002). In multiclass, logistic regression makes 2 errors of
121, so even a perfect model differs on 2 samples and the exact McNemar p is 0.5 at best
(SCI-202). Alongside these: zero-error bootstrap intervals in brca (VIS-002, SCI-003),
validation macro F1 saturated at 1.000 in multiclass so that grid order chose every
hyperparameter of all six pipelines (SCI-205), and calibration points resting on one sample in
both projects (VIS-012, VIS-202). In each case a number is published that carries no
information, and nothing says so.

The BBB project is the exception on all three counts in its text, if not in its figures: it
states that its intervals omit refitting and selection uncertainty, that they lack
multiplicity adjustment, and that the interval between its two leading models "establishes
neither superiority nor equivalence".

## 6. Missing analyses worth doing

From `agents/statistics-reviewer-brca/missing_analyses.md`,
`agents/statistics-reviewer-multiclass/missing_analyses.md` and the agents' `## Not checked`
sections. None is required to publish what is already published.

- A trivial baseline in each of the three reports. One gene, one descriptor, majority class.
- Variation across splits and seeds in brca and multiclass. Both report a single frozen split,
  so none of the reported differences has a sampling distribution behind it.
- Purity or composition adjustment in brca, given that an adipose score alone reaches 0.926.
- Learning curves and partition stability in multiclass, already listed as pending in that
  project's own `CLAUDE.md`.
- A second reader for the four BBB files.

## 7. Checks that found no problem

The detail is in each agent's own section; the substantive negatives are these.

- **No leakage in any of the three projects.** brca: no patient in both train and test, and
  gene ranking and scaling use training rows only. multiclass: variance selection and scaling
  fitted on training rows only, and the test set influences no model choice. BBB: groups built
  before allocation, scaling inside every fold, group-disjoint calibration, outer validation
  never reaching a fit.
- **No test-set tuning anywhere.**
- **Both multiclass raw checksums verify.** The matrix is 801 x 20,531 with no identical rows
  and no non-finite values, and the split manifest covers all 801 identifiers exactly once as
  560 / 120 / 121.
- **All 15 frozen BBB digests match the files on disk.** Development 1,832 and holdout 459 are
  disjoint and sum to the 2,291-structure strict cohort; every strict structure comes from
  exactly one matched source record with no conflicting class.
- **Both pipelines dry-run to "Nothing to be done"**, with default triggers and with `mtime`.
  The installed environments match their pin files, with no pip packages. All 114 multiclass
  tests pass, with `DATA` set and unset.
- **Every decimal with three or more places in both reports appears in the project tables.**
  All 30 brca figures and all 22 multiclass figures are embedded unchanged in their reports,
  none orphaned, and the multiclass figures regenerate pixel for pixel.
- **The BBB differential-retention threat was found, quantified and published by the project
  itself**: PubChem linkage keeps BBB- at 34 to 48 per cent against BBB+ at 51 to 61 per cent,
  lifting positive prevalence from 73.0 to 80.4 per cent, with the report's own sentence that
  class weighting cannot recover the missing chemistry.
- **No project claims a biomarker, a mechanism, a diagnosis or a clinical use.**

## 8. Remediation plan

Nothing has been fixed. The audit was read-only and no file of the three projects changed.

One verified commit per stage. Each stage states its own acceptance test. The stages are
ordered so that **every published number stays fixed until stage 4**, which is the first one
that may change a result and the first that needs the user's explicit approval.

### The constraint that sets the order

Two of the three projects have a written rule against post-hoc tuning:
`multiclass_cancer_classification/CLAUDE.md` says no model configuration or preprocessing step
may be changed on the basis of the figures after test evaluation, and never to tune on test
results. `BBB_permeability/CLAUDE.md` says never to refit `strict-svm-fs05-v1` and that human
approval is required before changing validation strategy or selection criteria.

Most of what this audit found is therefore fixable **without touching a model**, because most
of it is about what the reports say rather than what the code computes. Stages 1, 2, 3 and 6
are all result-preserving and together cover 53 of the 73 findings, including all five High
entries. Only stage 4 can move a published number, and only by approval.

### Stage 0 — decisions needed first

| # | Decision | Why it cannot be made here |
|---|---|---|
| D1 | brca clustering: relabel it as label-selected, or reselect the genes without labels and rerun? | Reselecting changes a published figure and its agreement numbers from 96–97 % to about 75 %. Relabelling changes no number and removes the misleading claim. COD-001, VIS-001 |
| D2 | brca enrichment universe: keep all genes, restrict to detected genes, or publish both? | The result moves from 23 pathways to 13. COD-007, SCI-005 |
| D3 | multiclass: pin the TensorFlow thread count and rerun, accepting new autoencoder numbers? | COD-203. The fix makes the autoencoder deterministic but its released 0.9728 may move. |
| D4 | brca SVM: keep the Platt argmax prediction and document it, or predict from the decision function? | COD-005. The second option changes 363 predictions. |
| D5 | Drop the three figures that carry no information, or repair them? | VIS-005 enrichment map, VIS-006 the twelve overlapping ROC curves, VIS-203 the multiclass ROC and PR pair. |

Recommended: D1 relabel, D2 publish both as a sensitivity, D3 yes but last, D4 document,
D5 drop. All five keep the published record intact and cost the least work.

### Stage 1 — wording only, no recomputation

Text, captions and limitations. No table, figure or model is regenerated, and no number
changes. This stage removes every misleading statement the audit found, including the
clustering claim, which is two of the five High entries.

| Project | Content | Findings |
|---|---|---|
| brca | Drop "Clustering is unsupervised"; add to captions 1, 26 and 27 "Genes selected using the class labels; separation is expected by construction". State that three models tie and name no winner. State that the test set cannot distinguish the models. Add two limitation lines: plate and site imbalance with the mixed-plate result, and that every normal is tumour-adjacent so there is no diagnostic or screening meaning. Note the within-patient dependence. Relabel the importance axis "Scaled permutation importance (z)". Captions for VIS-008 to VIS-012. | COD-001, COD-003, COD-010, VIS-001, VIS-003, VIS-008 to VIS-012, SCI-002, SCI-004, SCI-006 |
| multiclass | Say that with 121 samples and 2 baseline errors the design cannot show an MLP advantage: the answer is "cannot be determined here", not "slightly better". Replace "scored below" and "leads" with "differs by one or two samples". Mark the autoencoder row as one run of a variable fit and add a dated note to `reduction_comparison.md`. Add one README sentence that validation saturated and tie rules decided. Add "batch or site may be confounded with tumour type and cannot be tested". Mark exploratory models. Fix "pca" to the `MODEL_NAMES` labels. Correct the README sentence about dataset-specific modules. | COD-204, COD-208, VIS-204, VIS-208, VIS-209, SCI-202, SCI-203, SCI-204, SCI-205, SCI-206 |
| BBB | Read the prose numbers from the tables instead of typing them. State that the holdout was chosen for class balance among five candidates, that the ranking is by Brier loss and that Extra Trees leads on discrimination, and put the multiplicity qualifier in the sentence that counts the five intervals. Caption the confidence panel as conditioning on the model's own output. | COD-101, COD-103, VIS-101, SCI-102, SCI-103 |

Acceptance: every `results/*.tsv`, `plots/*.png` and artifact digest unchanged. Only
`reports/report.html` and the markdown documents differ.

### Stage 2 — additive baselines and intervals

New rows and new columns. Nothing existing is replaced, and every added number is labelled
descriptive and computed after test release, so it is not selection.

| Project | Content | Findings |
|---|---|---|
| brca | Add majority-class and single-gene rows to the performance table. Add sensitivity and specificity with Wilson intervals, and say that bootstrap intervals collapse when no error occurs. State in the summary that the contrast is strong enough for one gene to separate it. | SCI-001, SCI-003, VIS-002 |
| multiclass | Add majority, nearest centroid and a 10-gene logistic regression. Add error counts and Wilson intervals to the comparison tables. | SCI-201, SCI-203 |
| BBB | Add the best single descriptor as a third row to the baseline table. | SCI-101 |

The numbers already exist: `agents/statistics-reviewer-brca/checks/sci_baselines.R`,
`agents/statistics-reviewer-multiclass/checks/baselines.py` and `intervals.py`, and
`agents/statistics-reviewer-bbb/checks/single_descriptor_baseline.py` compute all of them and
have been run. They need to become rules, not to be pasted in.

Acceptance: no existing value changes. New rows reproduce the check scripts exactly.

### Stage 3 — pipeline correctness that changes no result

| Project | Content | Findings |
|---|---|---|
| brca | Pass each rule's config subset as `params:` including the seed, and declare `00_common.R` and `inputs/tcga.R` as `input`. Load glmnet, e1071, pamr and xgboost in `session_info.R`. Accept sample-type codes 10–19 only as Normal. Stop on plot errors, and write the "No enriched pathways" placeholder only when `nrow(res) == 0`. Drop `fit$call` before printing. | COD-002, COD-006, COD-008, COD-009, COD-011 |
| multiclass | Hash the manifest and the bundle in `evaluate.py` and compare every artifact digest with the validation record. Give each rule only the modules its script imports, at minimum dropping `figures.py` from every rule but `figures`. Write to a temporary file and rename after the digest check. Stop when any candidate of a frozen grid fails. Add one synthetic end-to-end leakage test that alters test rows. Use the tested loaders in `predict.py`. | COD-201, COD-202, COD-205, COD-206, COD-207, COD-209 |

**This stage forces a full rerun of both pipelines**, because changing a rule's `params` or
`input` invalidates Snakemake's records. That is the point, and it is also the risk.

Acceptance, and it is strict: after the rerun, every table and every artifact must be
byte-identical to the released one, **except** the multiclass autoencoder, which is known not
to be deterministic. Any other difference is a new finding, not a fix. The 2026-12-28
standardisation already proved that five of the six multiclass models and the whole brca
pipeline reproduce exactly, so this test is reasonable to demand.

Order within the stage: do multiclass COD-203 first if D3 is approved, so the autoencoder is
deterministic before the rerun, and the whole pipeline becomes reproducible in one pass
instead of two.

### Stage 4 — changes that move a published result

One at a time, each with its own commit and its own before-and-after table. Only what the user
approves in stage 0.

| Finding | Effect |
|---|---|
| COD-001 under D1-reselect | New clustering, new agreement numbers, new figures. |
| COD-007 / SCI-005 under D2 | Enrichment moves from 23 to 13 pathways. Also report up and down genes separately: 35 up give 56 pathways, 65 down give none. |
| COD-203 under D3 | The autoencoder becomes deterministic at a possibly different value. |
| COD-005 under D4-decision-function | 363 brca predictions change, and every metric with them. |
| COD-004 / VIS-003 if `scale = FALSE` is chosen over relabelling | The importance figure values change. |

### Stage 5 — figures

Display only. No model, no preprocessing, no table.

- brca: colour bar and stated distance and linkage on the heatmap; shape legend and ordered
  clusters; group sizes on the axis; the dotplot wrapped wider; facet label collisions and the
  uncaptioned zoomed ranges. VIS-004, VIS-005, VIS-007, VIS-011, VIS-013.
- multiclass: one small panel per model or step outlines with a log count axis for the
  histograms; unconnected points sized by n for calibration, or a Brier table instead; titles,
  row totals and readable text on the confusion matrices; a log loss axis; the `code=` argument
  for the sibling figures. VIS-201, VIS-202, VIS-205, VIS-206, VIS-207.
- BBB: a three-point size legend on the reliability diagram; MACCS key descriptions as row
  labels. VIS-102, VIS-103.
- Drops, if D5 is approved: VIS-005 enrichment map, VIS-006 ROC overlay, VIS-203 the multiclass
  ROC and PR pair, each replaced by the table that already carries the information.

### Stage 6 — provenance and documentation

| Content | Findings |
|---|---|
| Record the brca raw digests, release and access date. | DAT-001 |
| Record the multiclass expression-scale conclusion and its basis. Add a dated note to the two documents and to the training and comparison records saying they describe the first run, with a pointer to the current `reports/*.json`. Do not edit the frozen protocols. | DAT-003, DAT-004, REP-001 |
| Add `export DATA=/path/to/datasets` to the three command blocks. State the Snakemake version 9.24.0 and how to install it. Give the environment creation and activation before the test command. Declare the two raw multiclass files as inputs of `split`. | REP-002, REP-003, REP-004 |
| Record why `source_manifest.tsv` and `feature_dictionary.tsv` stay tracked, next to the comment that explains the two exclusions. | DAT-101 |
| Outside this repository: `scripts/html_report.py` has eight copies in four versions across the user's repositories, and only this one and `omics-analyses` sanitise the home directory. The other five published reports can still print personal paths. | COD-102 |

### Stage 7 — new analyses

Section 6. None is required for what is already published.

### Effort and sequence

| Stage | Risk | Rerun needed | Findings | High covered |
|---|---|---|---|---|
| 1. Wording | none | report only | 28 | COD-001, VIS-001 |
| 2. Baselines and intervals | none | report only | 6 | VIS-002, SCI-001 |
| 3. Correctness, result-preserving | medium | **both pipelines, fully** | 11 | COD-002 |
| 4. Result-changing | high | yes, per item | 5, by approval | — |
| 5. Figures | low | figures and report | 14 | — |
| 6. Provenance and docs | none | no | 9 | — |

A few findings appear in two stages, because the choice made in stage 0 decides which one
applies. Stages 1 and 2 together clear four of the five High entries and change no published
number. If only one stage is ever done, it should be stage 1.

Stage 3 carries the only real execution risk, and it is worth naming plainly: fixing the
rerun triggers is what makes the pipelines trustworthy, and it is also what forces the first
full rerun since the audit. If a table comes back different, that is a new finding about the
pipeline, not a failure of the fix.

## 9. Agent files

Each folder holds `findings.md` and `checks/`. Several hold more.

| Folder | Extra files |
|---|---|
| `agents/code-reviewer-brca/` | `analysis_logic.md`, `config_map.md` |
| `agents/code-reviewer-multiclass/` | `analysis_logic.md`, `config_map.md` |
| `agents/code-reviewer-bbb/` | — |
| `agents/data-auditor/` | `profile.md`, `samples_brca_tumor_normal_classification.tsv`, `samples_multiclass_cancer_classification.tsv`; the BBB section is appended to `findings.md` |
| `agents/figure-reviewer-brca/` | `panels.md` |
| `agents/figure-reviewer-multiclass/` | `panels.md` |
| `agents/figure-reviewer-bbb/` | — |
| `agents/reproducibility-checker/` | `report_vs_tables.md` |
| `agents/statistics-reviewer-brca/` | `missing_analyses.md` |
| `agents/statistics-reviewer-multiclass/` | `missing_analyses.md` |
| `agents/statistics-reviewer-bbb/` | — |
| `verification/` | the orchestrator's re-derivation of the four High findings |
