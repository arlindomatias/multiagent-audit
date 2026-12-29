# Independent verification of the High findings

The orchestrator re-derived each High finding from the repository, without reusing the
reporting agent's reasoning. Commands and numbers below. Nothing in the audited repository
was changed.

No finding is Critical, so nothing here invalidates a published result. Three of the four
High findings are about what the report says, not about what the code computes.

## COD-001 and VIS-001 — the clustering is not unsupervised. CONFIRMED.

Reported by `code-reviewer-brca` and `figure-reviewer-brca`.

The chain, read directly:

1. `scripts/classification/03_feature_selection.R:14` — `ranking <- bss_wss(X, samples$class)`.
   BSS/WSS is the ratio of between-class to within-class sum of squares. It takes
   `samples$class`, the Tumor/Normal label, and it is computed on the **full cohort**, all
   1,212 samples, train and test together.
2. `scripts/classification/workflow.smk:122` — that ranking is written to
   `results/feature_selection/top_genes_full_cohort.tsv`.
3. `scripts/classification/workflow.smk:216-220` — `rule clustering` takes that file as
   `top_genes`.
4. `scripts/classification/06_clustering.R:11-12` —
   `top <- fread(inp$top_genes); X <- scale(read_expression(inp$expression)[, top$feature_id])`,
   then k-means or PAM on `X`.

So the clustering runs on the genes that separate the two classes best, chosen with the labels
of every sample it then clusters. Recovering the classes at 96 to 97 per cent agreement is
circular, and the report presents it as independent evidence.

The same genes drive the heatmap, which additionally colours the columns by class
(`03_feature_selection.R:39`, `ColSideColors = CLASS_COLORS[...]`).

Worth saying in the project's defence: the code is honest about itself. The header of
`06_clustering.R:2` reads "unsupervised clustering of the top full-cohort genes", and
`03_feature_selection.R:2-3` reads "descriptive BSS/WSS ranking on the full cohort ... Not used
by the classifiers (they rank genes on the training set only, script 02)". The defect is in the
report's wording and in the missing caption, not in a mistaken computation.

## COD-002 — a config change reruns only the report. CONFIRMED.

Reported by `code-reviewer-brca`.

1. `grep -n "config.yaml" scripts/classification/workflow.smk` returns exactly one line, 310,
   inside the `report` rule: `config=["config.yaml"]`. No analysis rule declares it.
2. `grep -n -A3 "^    params:" scripts/classification/workflow.smk` returns exactly one block,
   at line 337, also in the `report` rule. No analysis rule declares a `params` derived from
   the config, so Snakemake's `params` rerun trigger has nothing to compare.
3. `scripts/classification/00_common.R:20` — `cfg <- snakemake@config`. Every script reads the
   config object at runtime, which Snakemake does not track.
4. `scripts/classification/03_feature_selection.R:5` —
   `source(file.path(snakemake@scriptdir, "00_common.R"))`. The shared helper is sourced at
   runtime, so the `code` rerun trigger, which hashes the `script:` file, never sees it. The
   same applies to `inputs/tcga.R`.

Consequence: editing `config.yaml` rebuilds `reports/report.html` alone, and editing
`00_common.R` or `inputs/tcga.R` rebuilds nothing. New settings would be described by a new
report sitting on top of tables computed under the old ones.

## VIS-002 and SCI-003 — specificity 1.000 with a zero-width interval. CONFIRMED by arithmetic.

Reported by `figure-reviewer-brca` and `statistics-reviewer-brca`.

The test set holds 34 normals (`agents/data-auditor/profile.md`). A model that misclassifies
none of them has an observed specificity of exactly 1.000, and a nonparametric bootstrap of a
vector with no errors resamples zeros forever: every replicate gives 1.000, so the interval has
zero width. That is a property of the resampling, not evidence of certainty. The Wilson
interval for 34 of 34 has a lower bound of 0.898, which is the honest statement.

No computation was needed to confirm this; it follows from 34 and from how the interval is
built.

## SCI-001 — no baseline, and one gene nearly matches the models. CONFIRMED by re-running.

Reported by `statistics-reviewer-brca`. The orchestrator ran its check script unchanged:

```
cd brca_tumor_normal_classification
.snakemake/conda/282c9a6a1f3bedc256866a83f7daf819_/bin/Rscript \
  <audit>/agents/statistics-reviewer-brca/checks/sci_baselines.R
```

Output:

```
majority class (test): sens 1  spec 0  BA 0.5
train BSS/WSS rank 1 CPA1    test 0.9119 0.9706 0.9412
train BSS/WSS rank 2 NEK2    test 0.9848 0.8824 0.9336
train BSS/WSS rank 3 MYOC    test 0.8875 0.9412 0.9144
train BSS/WSS rank 4 CA4     test 0.9301 1.0000 0.9650
train BSS/WSS rank 5 LRRC3B  test 0.9635 0.8824 0.9229
best gene by TRAINING BA: SPRY2  train 0.9844  test 0.9696 1.0000 0.9848
genes with test BA > 0.95: 59   > 0.90: 531 of 20228
genes BH<0.05: 16626   and |log2FC|>1: 4247
adipose score:       AUC 0.049  one-threshold test BA 0.926
proliferation score: AUC 0.971  one-threshold test BA 0.883
immune score:        AUC 0.587  one-threshold test BA 0.632
stroma score:        AUC 0.696  one-threshold test BA 0.680
```

One gene, SPRY2, with one threshold, both chosen on the training rows only, reaches test
balanced accuracy 0.9848. Fifty-nine single genes exceed 0.95 and 531 exceed 0.90. Of 20,228
genes, 16,626 are significant at BH < 0.05 and 4,247 of those also move by more than twofold.

This confirms the finding and sets its severity. The twelve models are not wrong; the report
simply never tells the reader that the task is one a decision stump nearly solves, so the
reader cannot judge what the comparison achieved.

The same run supports SCI-005: an adipose composition score alone reaches balanced accuracy
0.926, which is what a tumour-versus-adjacent-normal contrast in bulk tissue would predict
before any cancer biology is invoked.

## Not re-verified

- The Medium and Low findings of every agent. They were read but not independently re-derived.
- `statistics-reviewer-multiclass` had not delivered when this was written.
- The BBB findings, which the orchestrator wrote, are not independently verified by a second
  party. Their check scripts are in `agents/data-auditor/checks/bbb_*.py` and
  `agents/statistics-reviewer-bbb/checks/`, and both run read-only.
