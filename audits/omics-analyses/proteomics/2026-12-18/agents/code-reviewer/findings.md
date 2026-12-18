# code-reviewer findings: code and pipeline

`R` = `scripts/ACT_mcelroy_limma_ijms730741.R`. `<copy>` = a clone of commit a5f4aa4. R checks: `Rscript checks/<x>.R <copy>`.

[COD-001] Agent: code-reviewer | Severity: High | Confidence: High
Category: method
Projects affected: proteomics
Location: R:111-112; README "Current results"; report sections "Differential abundance" and "GSEA"
Description: Each sample is centred on the median of the proteins detected in that sample. Samples detect very different numbers of proteins (208 to 1,190 missing before the filter), so the medians are not taken over the same proteins. When the medians come from the 3,596 proteins detected in all 8 samples, the overall shift towards ACT disappears and many published results change. The sensitivity is certain. The data cannot show which centring is right, but the own-detected median is the one that depends on detection depth.
Evidence: `check_de.R`: the shifts differ from the complete-protein shifts by +0.27, +0.42, -0.20, -0.17 (Sham 1-4) and +0.20, -0.08, -0.25, -0.20 (ACT 1-4). `check_norm_gsea.R`, seed 42: median logFC 0.118 -> -0.042; calls 29 up / 9 down -> 14 up / 15 down; GO 104 (79 up / 25 down) -> 93 (30 up / 63 down), 42 shared with the same sign. `check_norm_terms.R`: 14 of 29 up calls, 9 of 9 down calls and 10 of 20 "robust" calls remain. The top 10 GO terms per direction in the report all stay significant with the same sign. In KEGG, oxidative phosphorylation (padj 5.9e-4 -> 0.072) and the neurodegeneration pathways (Alzheimer 0.40, Parkinson 0.53, ALS 0.42, Huntington 0.58, multiple diseases 0.35) do not; ribosome does (6.8e-5). With complete proteins only and no imputation the pattern is the same (94 GO, 83 up / 11 down -> 125, 46 up / 79 down).
Recommendation: Compute the shifts from proteins quantified in all samples (or justify another reference), report the other choice as a sensitivity analysis, and withdraw the neurodegeneration statement unless it holds in both.
Related: COD-003

[COD-002] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: R:203-214; report KPI "20 / 38 DE calls robust without imputation" and section "Sensitivity to imputation"; README
Description: For a protein without missing values, the fits with and without imputation use the same data, so the check tests nothing. Most "robust" calls are of this kind, and the headline number makes the imputed calls look more reliable than they are.
Evidence: `results/ACT_vs_Sham_limma_all.csv`: 20 calls have no missing value, 17 of them "robust". 18 calls have at least one imputed value, and only 3 hold (Fam151b, Cdh8, Btf3). The logFC correlation of 0.655 also mixes both groups: 1.00 for complete proteins, 0.46 for proteins with missing values.
Recommendation: Report the check only for calls with imputed values (3 of 18) and label the other 20 "no imputed values".
Related: COD-003, COD-004

[COD-003] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R:116-125
Description: One random imputation (seed 42) decides part of the DE list.
Evidence: `check_de.R`, seeds 1-200: 29 to 43 calls (median 36; published 38). Of the 38 published calls, 24 appear in >= 95% of seeds and 9 in fewer than 50%. 113 different proteins are called at least once. Shuffling only the row order at seed 42 gives 33 calls, 26 of them published. GO terms with imputation seeds 1-4 (same GSEA seed): 83 to 101, against 104.
Recommendation: Repeat the imputation over many seeds and report call frequency, or test only proteins with enough observed values.
Related: COD-001, COD-002

[COD-004] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R:203-205; columns `noimp_P.Value`, `noimp_adj.P.Val`; report Table 4
Description: `contrasts.fit` uses one coefficient correlation for all proteins. With missing values and a non-orthogonal design (`~ 0 + group + batch`) its standard errors are approximate, so the published no-imputation P values are not exact. The main, imputed fit is not affected.
Evidence: `check_de.R` refits with `~ group + batch` and reads the group coefficient directly. logFC is identical, but P differs by more than 1% for 1,424 proteins, by up to 0.85 log10 units (7-fold). Nr2f1: 0.128 -> 0.041; Map3k4: 0.117 -> 0.036; Exosc5: 0.061 -> 0.043. The robust count stays at 20. In the imputed fit the largest P difference is 5e-14.
Recommendation: Fit the sensitivity model with `~ group + batch` and use the `groupACT` coefficient.
Related: COD-002

[COD-005] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: proteomics
Location: Snakefile:15-19 and rule `report` input; R:356-385; scripts/report.py:31-32, 211-242
Description: KEGG, ORA and enrichment plots are not declared as outputs, never deleted, and read by the report from fixed paths. If KEGG is unreachable or disabled, or ORA finds nothing, files from an earlier run enter the report as current. **No stale file exists now:** the rerun creates the same set of tables, and all 15 embedded figures equal the files in `plots/`.
Evidence: `check_stale.py` on a copy, with `n_gsea_kegg` = NA and an old ORA table: the report still shows "12 KEGG pathways" and the old ORA term. Dry-runs after `--touch`: changing or deleting `results/gsea_KEGG.csv` and `plots/gsea_GO_dotplot.png` gives "Nothing to be done".
Recommendation: Delete the optional files at the start of the R script, always write KEGG and ORA tables (empty if needed), and declare them as outputs and report inputs.

[COD-006] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: proteomics
Location: R:327-361
Description: The seed is set before gseGO but not before gseKEGG, which uses whatever random state the GO step and its plots leave. Editing a GO plot can change the KEGG result. The numbers of terms also depend on the seed, although README and report give them without that caveat.
Evidence: `check_gsea.R`: KEGG with `set.seed(42)` immediately before gives 14 pathways, not the published 12; seeds 1-15 give 11 to 16, with 11 pathways in all runs. GO gives 104 at seed 42 (same set as committed) and 95 to 116 for seeds 1-8, with 85 terms in all runs. The DOSE `seed = TRUE` problem does not apply (`seed = FALSE` is used).
Recommendation: Call `set.seed(cfg$seed)` before gseKEGG and raise `nPermSimple`; describe counts as approximate.

[COD-007] Agent: code-reviewer | Severity: Medium | Confidence: High
Category: bug
Projects affected: proteomics
Location: R:187-192, 271-279
Description: The analysis stops when 0 or 1 protein is called, because the heatmap code needs at least two rows. Today the unadjusted-P fallback hides this: no protein passes FDR (minimum 0.653), so removing the fallback, as was done in bulk-rna-seq, would break the pipeline before GSEA. The code also applies the fallback when no protein passes FDR **and** the fold-change cutoff, while README and report say "if no protein passes FDR".
Evidence: `check_edge.R`: both cases end in an error. `check_de.R`: 0 proteins with FDR < 0.05.
Recommendation: Skip the heatmap (or write a placeholder) below two proteins, and align the text with the rule.

[COD-008] Agent: code-reviewer | Severity: Low | Confidence: High
Category: docs
Projects affected: proteomics
Location: CLAUDE.md, "Analysis script structure", item 7; R:323
Description: CLAUDE.md says GSEA uses the ranked logFC list. Code, README and report use sign(logFC) x -log10(P). The choice matters: ranking by logFC gives 10 GO terms instead of 104, 7 of them shared (`check_gsea.R`).

[COD-009] Agent: code-reviewer | Severity: Low | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: R:208-223; report section "Sensitivity to imputation"
Description: The report does not show what only the no-imputation fit finds: 23 proteins pass the same cutoffs only there, and Antkmt has FDR 0.0485 (logFC 7.4, one missing ACT value). "No protein passes FDR" is true for the main fit only.

[COD-010] Agent: code-reviewer | Severity: Low | Confidence: High
Category: data
Projects affected: proteomics
Location: R:316-319
Description: 154 symbols do not map to Entrez and are dropped from GSEA and ORA, including the DE protein Fam49b; 125 of them are known aliases in org.Mm.eg.db. 57 tested proteins have no symbol, including a DE call (Q8WUR0, C19orf12 homolog) that appears without a name in the report. For 123 genes with several proteins the smallest P is kept; in 54 the proteins have opposite signs. Keeping the most abundant protein instead gives 102 GO terms, 98 shared, so this choice has little effect.

[COD-011] Agent: code-reviewer | Severity: Low | Confidence: High
Category: docs
Projects affected: proteomics
Location: config/config.yaml; R:77, 90-91; scripts/report.py:18, 51, 102, 123, 197-198
Description: `dataset` is never read. `groups.reference` and `groups.treatment` change only the report text, because R hard-codes Sham and ACT: swapping them would mislabel the report. Some report conclusions are fixed text, against the rule in CLAUDE.md. See `config_map.md`.

[COD-012] Agent: code-reviewer | Severity: Low | Confidence: High
Category: docs
Projects affected: proteomics
Location: R:330-335, 378-379; report section "Over-representation (ORA)"
Description: The number of GO terms tested is not saved, and 46 terms for which fgsea could not compute P are dropped with only a log warning. The ORA background is 4,741 annotated genes, not the "~5,200-protein background" in the report. ORA is empty because no term passes: the smallest adjusted P is 0.28 (up, 28 genes) and 0.22 (down, 8 genes).

[COD-013] Agent: code-reviewer | Severity: Low | Confidence: High
Category: data
Projects affected: proteomics
Location: scripts/prepare.sh:24-35
Description: The script does not check the six annotation columns or that four Sham and four ACT samples were found, and does not say that contaminant flags are missing from the source. A misplaced ACT-MnBuOE column does stop it (KeyError), and swapped Sham/ACT columns are still labelled correctly. The current output is right.

## Checks that found no problem
- **Rerun:** all five `results/*.csv` are byte-identical to the committed files, with limma 3.66.0 instead of 3.68.5 (`compare_rerun.py`).
- **prepare.sh:** rerun output byte-identical; all eight iBAQ columns and the protein ids equal the workbook (`check_prepare.py`).
- **Contrast direction, joins, duplicates:** refit agrees; protein ids are unique; 5,200 rows before and after the joins; no ties in the ranking.
- **Batch:** it is a term in the model; the batch-corrected matrix goes only to PCA and heatmap.
- **fgsea backend:** serial and 2-worker runs give the same GO terms at seed 42.
- **Contaminants:** no `CON__` or `REV__` ids and no non-mouse headers. `Alb` and `Krt76` are ordinary mouse entries.
- **Rerun triggers:** a changed seed reruns the analysis and the report.

## Not checked
- The pinned environment itself (not on disk). The identical rerun makes a limma version effect unlikely.
- Analysis warnings of the published run: `logs/limma_analysis.log` is absent. The warnings quoted come from my rerun.
- Whether a changed `env/limma.yaml` reruns the analysis with `--use-conda`: my dry-run was confounded by missing metadata in the copy. Without `--use-conda` only the report reruns.
- Full report rebuild in the pinned environment; only `report.py` was run, on a copy.
- Whether only-by-site proteins were removed upstream: the workbook has no such flag.

## Hand-offs
- **statistics-reviewer:** COD-001 (which normalisation reference is defensible; do camera/fry and label permutation agree for ribosome, mitochondria and chromatin?), COD-003, and whether the fallback should stay.
- **data-auditor:** is the replicate-pair batch documented anywhere? Alb and Krt76 as blood and handling markers; outdated symbols and blank names (COD-010).
- **figure-reviewer:** the 20/38 KPI (COD-002), the DE row without a name, the fixed conclusions in `report.py` (COD-011).
- **reproducibility-checker:** undeclared outputs (COD-005), KEGG as a live source and its seed (COD-006), missing analysis log, env changes and rerun triggers.
