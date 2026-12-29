[COD-001] Agent: code-reviewer-brca | Severity: High | Confidence: High
Category: method
Projects affected: brca_tumor_normal_classification; shared scripts/classification/{03,06}*.R and report.py
Location: scripts/classification/03_feature_selection.R:14; 06_clustering.R:11-13; report.py:294-296 (report section "Clustering")
Description: Clustering runs on the 100 genes with the highest BSS/WSS computed with the Tumor/Normal labels of all samples. The report then says "Clustering is unsupervised" and gives the agreement with those same labels. The agreement is circular and overstates how well expression separates the classes without labels. The limitation line calls the step "descriptive" but does not say the agreement is inflated by construction.
Evidence: checks/cod001_clustering_circularity.R. Published genes: k-means 95.9%, PAM 96.9%. Top-100 variance genes, no labels, same scaling and seed: 75.7% and 74.8%. A constant "Tumor" call gives 90.8% (1100/1212).
Recommendation: Select clustering genes without labels (for example by variance, `modules.clustering`). Otherwise state in the section that genes were chosen with the labels, so agreement is not evidence of separation.

[COD-002] Agent: code-reviewer-brca | Severity: High | Confidence: High
Category: reproducibility
Projects affected: brca_tumor_normal_classification; any project including scripts/classification/workflow.smk
Location: scripts/classification/workflow.smk:78-283 (rules have no `params` from config), :332 (only `report` lists config.yaml); 00_common.R and inputs/tcga.R are not rule inputs
Description: Changing config values (seed, test_fraction, model options, n_top, bootstrap, thresholds) reruns only the report. The new report then shows the new settings next to results computed with the old ones. Edits to 00_common.R (metrics, BSS/WSS, folds) or inputs/tcga.R rerun nothing. The project README says existing models are left untouched when a model is added, but editing an existing model's options also leaves them untouched.
Evidence: checks/cod002_rerun_triggers.sh. seed 33->1, test_fraction 0.3->0.5, ntree 500->50, n_top 100->50, bootstrap 2000->100: jobs = report, all. Appending a line to 00_common.R or inputs/tcga.R: "Nothing to be done". Control edit of models/knn.R schedules 3 classify jobs. The software-env trigger was excluded because it fires on any copy without the conda prefix. No current mismatch between published results and config was observed.
Recommendation: Pass each rule's config subset as `params:` (seed included) and add 00_common.R (and tcga.R where sourced) as `input`.

[COD-003] Agent: code-reviewer-brca | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared report.py
Location: scripts/classification/report.py:86, :94, :104 (KPI and Summary)
Description: The "best" model is the first row after sorting by test balanced accuracy then AUC. Three models tie exactly. The report names one as having the best balanced accuracy and does not mention the tie. The winner is also picked on the test set among 12 models.
Evidence: results/classification/*_metrics.tsv: knn_k1, svm_linear, svm_radial all 0.998480 (1 error each). svm_linear is named only by the AUC tie-break (0.99991). pairwise_tests.tsv: 0 of 66 pairs significant.
Recommendation: List all tied models and state that the differences are not significant.

[COD-004] Agent: code-reviewer-brca | Severity: Medium | Confidence: High
Category: bug
Projects affected: brca_tumor_normal_classification; shared models/random_forest.R
Location: scripts/classification/models/random_forest.R:18-26; results/classification/rf*_genes.tsv column `weight`; rf*_genes.png axis; report gene tables
Description: `importance(fit)` defaults to scale=TRUE, so the value is the permutation accuracy decrease divided by its standard error. It is labelled "Mean decrease in accuracy". Magnitudes are off by about three orders and the gene ranking differs from the raw one.
Evidence: checks/cod004_005_models.R. FIGF: published 11.04, raw mean decrease 0.0129. B3GALT1 (5.76, raw 0.0011) ranks above HSD17B6 (5.58, raw 0.0023).
Recommendation: Use `importance(fit, scale = FALSE)` or relabel as scaled importance (z-score).

[COD-007] Agent: code-reviewer-brca | Severity: Medium | Confidence: Medium
Category: method
Projects affected: brca_tumor_normal_classification; shared 07_enrichment.R
Location: scripts/classification/07_enrichment.R:16
Description: The universe is every gene with an Entrez id, including 278 genes that are zero in all samples and many barely detected ones. This matches the documentation, but the pathway list depends strongly on it. Confidence in the best choice of universe is the statistics reviewer's call.
Evidence: checks/cod007_universe.R: 23 pathways with all 20,531 genes, 23 without all-zero genes, 13 with genes detected in at least 20% of samples.
Recommendation: Restrict the universe to detected genes, or report the sensitivity.

[COD-005] Agent: code-reviewer-brca | Severity: Low | Confidence: High
Category: method
Projects affected: shared models/svm.R
Location: scripts/classification/models/svm.R:17, :25-27
Description: With probability=TRUE, the predicted class is the Platt probability argmax, not the sign of the class-weighted decision function. Platt scaling is fitted by internal folds that ignore patient grouping. The report does not say this. For svm_radial the decision function makes 2 test errors, the published prediction 1. svm_linear is unaffected.
Evidence: checks/cod004_005_models.R.
Recommendation: Document it, or predict classes from the decision function.

[COD-006] Agent: code-reviewer-brca | Severity: Low | Confidence: High
Category: reproducibility
Projects affected: brca_tumor_normal_classification; shared session_info.R
Location: scripts/classification/session_info.R:4; reports/sessionInfo.txt (embedded in the report)
Description: The header claims every package used by the pipeline, but glmnet, e1071, pamr and xgboost are not loaded. Their versions are missing from the report. The rule also has no inputs.
Evidence: `grep -ciE "glmnet|e1071|pamr|xgboost" reports/sessionInfo.txt` gives 0.
Recommendation: Load the four packages in session_info.R.

[COD-008] Agent: code-reviewer-brca | Severity: Low | Confidence: High
Category: bug
Projects affected: shared inputs/tcga.R, used by inputs/firehose_rsem.R and 08_copy_number.R
Location: scripts/classification/inputs/tcga.R:15
Description: Any sample-type code >= 10 becomes "Normal", including control analytes (20-29). Latent: this cohort has only 1, 6, 11 in expression and 1, 6, 10, 11 in copy number.
Recommendation: Accept 10-19 only as Normal and drop the rest.

[COD-009] Agent: code-reviewer-brca | Severity: Low | Confidence: High
Category: bug
Projects affected: shared 07_enrichment.R, 00_common.R
Location: scripts/classification/00_common.R:36-39; 07_enrichment.R:28-44
Description: save_plot() turns a plotting error into a log message. The enrichment script then writes a placeholder saying "No enriched pathways", even when pathways exist and the plot failed. emapplot with exactly 1 pathway also gets that text.
Recommendation: Stop on plot errors, or write the placeholder only when `nrow(res) == 0`.

[COD-010] Agent: code-reviewer-brca | Severity: Low | Confidence: High
Category: docs
Projects affected: shared report.py; both READMEs
Location: scripts/classification/report.py:220, :246, :258, :338, :349; brca README "The report uses envs/report.yaml there"; scripts/classification/README.md "Files" table (`envs/` holds `ml` and `report`)
Description: Shared report text hard-codes dataset- or config-specific claims (kNN k = 1, "tumor sample with much normal tissue", copy-number normals "mostly blood, code 10"). Both READMEs still point to the old report environment; it is scripts/envs/report.yaml.
Recommendation: Derive the text from config and data, and fix the paths.

[COD-011] Agent: code-reviewer-brca | Severity: Cosmetic | Confidence: High
Category: bug
Projects affected: shared models/random_forest.R, models/svm.R
Location: random_forest.R:16-17; svm.R:23-24
Description: `do.call` stores the data inside `fit$call`, so `print(fit)` dumps the training matrix into the log (about 1.46 MB per log, four logs). The same call is saved in the model .rds.
Recommendation: Pass the data as names (`quote`) or drop `fit$call` before printing.

## Checks that found no problem
- Leakage in the classifiers: split uses only group and class; 0 groups shared between train and test; BSS/WSS ranking, kNN scaling, SVM scaling, DLDA statistics, pamr and glmnet CV use training rows only; the full-cohort ranking does not feed any classifier.
- All 12 models use the same split file, and 05 recomputes each metrics file from predictions and stops on mismatch.
- CV folds (glmnet, pamr) keep patients together, including pamr replicates.
- pamr: CV takes the folds given; gene count of the refit formula (7) matches the CV size at the chosen threshold.
- Sign/reference levels: positive = Tumor = second level; log2FC is positive minus negative; linear SVM weights are oriented; xgboost and glmnet probabilities are for Tumor.
- Positional matches: identical() or stopifnot on sample ids before use in 02, 04, 05.
- Seeds: every random step (split, heatmap subsample, model fits, folds, bootstrap, clustering) follows set.seed(SEED); xgboost nthread = 1. Determinism was not tested by rerun.
- Bootstrap: group-level and paired; DeLong and McNemar implementation read, no coding error found.
- Disabled modules and removed models are not embedded from stale files (report iterates config).
- Identifiers: one duplicated symbol (SLC35E2, two Entrez ids), no effect seen; no Excel dates path.
- Dry-run metadata: with the env trigger excluded, the copy is up to date.
- Logs: no R warnings recorded by grep.

## Not checked
- No model was retrained; numeric reproduction and bit determinism are untested.
- matrix adapter was read but not executed (no second dataset).
- envs/ml.yaml against the pin file.
- html_report.py, figure appearance.

## Hand-offs
- statistics-reviewer-brca: COD-001 and COD-007. Also: McNemar and DeLong treat tumor/normal samples of one patient as independent; 34 test normals; BA ties; Platt argmax (COD-005); n_top and hyperparameters fixed in config, no nested CV.
- data-auditor: 7 metastatic (06) samples are pooled with primary tumors; 278 genes are all zero; copy-number rows are aliquots, check participants with several.
- figure-reviewer-brca: rf genes axis label (COD-004); enrichment placeholder logic (COD-009); clustering plots coloured by the labels used for gene selection.
- reproducibility-checker: COD-002 and COD-006. The session R env used here is .snakemake/conda/282c9a6a1f3bedc256866a83f7daf819_.
