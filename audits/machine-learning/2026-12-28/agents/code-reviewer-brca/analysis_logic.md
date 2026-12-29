# What the code actually does (brca_tumor_normal_classification)

1. **prepare** (01, inputs/firehose_rsem.R): 1212 samples x 20531 genes. Class from TCGA type code: < 10 Tumor (1100: 1093 primary, 7 metastatic), else Normal (112, code 11). group = participant. log2(RSEM + 1). No expression filter.
2. **split** (02): groups stratified by "has a Normal sample"; 30% of groups per stratum to test (seed 33). Train 849 (78 N, 771 T), test 363 (34 N, 329 T). BSS/WSS ranked on train; constant genes dropped (20228 left). "all" therefore means 20228.
3. **feature_selection** (03): BSS/WSS on all 1212 samples with labels; top 100. Heatmap: 112 N + 112 random T, row z-scores clipped to +-3.
4. **classify** (04 + models/): same split. n_features 100 = top train BSS/WSS; all = 20228. No outer CV, no tuning except glmnet lambda.1se (10 grouped folds, deviance, unweighted) and pamr threshold (10 grouped folds, balanced error, largest threshold at minimum). Other hyperparameters fixed in config.
   - knn: train z-score; score = vote share.
   - rf: 500 trees; rf_balanced samples n_min per class. Weight = scaled permutation importance (COD-004).
   - svm: class weights inverse to size; class = Platt argmax (COD-005).
   - pamr: normals replicated 10x; equal priors; 7 genes.
   - xgboost: scale_pos_weight = neg/pos, 200 rounds, subsample 0.8, colsample 0.8 (the last two are not in config); threshold 0.5.
   - glmnet: unweighted; threshold 0.5. weight = coefficient x train sd.
   - dlda: balanced prior.
5. **compare_models** (05): 2000 bootstrap resamples of test groups, paired, percentile CI (NA dropped). Exact McNemar and DeLong on samples (not groups), Holm over 66 pairs.
6. **clustering** (06): k-means (nstart 20) and PAM, k = 2, z-scored top 100 full-cohort genes (label-selected, COD-001).
7. **enrichment** (07): ORA of the top 100 (up and down together), universe = all 20531 Entrez ids, BH, p.adjust < 0.05 and the package default qvalue < 0.2.
8. **copy_number** (08): per aliquot, length-weighted fraction of segmented length with Segment_Mean > 0.2 or < -0.2; 2199 rows, all chromosomes in the file. Independent of the expression samples.
9. **report**: "best" = max balanced accuracy, then AUC, on test (COD-003).

Differences from README/report: COD-001 (clustering called unsupervised), COD-004 (importance label), COD-006 (session info), COD-010 (stale env paths). The "all genes" wording means non-constant training genes. The split, training-only fitting and metrics match the documentation.
