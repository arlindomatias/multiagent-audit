# Config key -> reader -> effect

| Key | Read by | Effect |
|---|---|---|
| dataset, title | workflow.smk report params | report title, subtitle |
| description, group_name, feature_name, report.sample_columns | report.py (group_name also 00_common.R) | wording, sample table |
| input.dir, expression, format | workflow.smk, 01 | raw path, adapter |
| input.transform | 01 | log2p1 / none |
| classes.negative, positive, map, colors | 00_common.R, 01, inputs/tcga.R, report.py | labels, levels, colours |
| feature_selection.n_top | 03, report.py | size of full-cohort list |
| split.test_fraction | 02, report.py | test share of groups |
| models.<id>.* | workflow.smk, 04, models/ | one job per model |
| evaluation.* | 04, 05, report.py | CI level, bootstrap, log-loss clip, bins |
| modules.clustering.* | workflow.smk, 06 | methods, k, nstart |
| modules.enrichment.* | workflow.smk, 07, report.py | organism, cutoff, emapplot size only |
| modules.copy_number.* | workflow.smk, 08, report.py | file, threshold, example sample (log only) |
| seed | 00_common.R | every R step (default 123) |

No unread keys. No config key reruns a step other than report (COD-002).

Hard-coded in shared scripts: dotplot showCategory = 20; heatmap clip +-3; top 20 genes per plot; type codes and tissue names (tcga.R, 08); model defaults (xgboost subsample/colsample 0.8, nfolds 10, lambda.1se); dataset-specific report text (COD-010); enrichPathway qvalueCutoff default.
