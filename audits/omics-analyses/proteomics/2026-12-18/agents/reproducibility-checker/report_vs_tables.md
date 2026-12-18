# Report and documents against the tables

Commit a5f4aa4. Produced by `checks/check_numbers.py`, `checks/report_integrity.py` and `checks/pca_batch.R`.
The calls are recomputed from P, log2FC and the no-imputation columns, not from the `status` column.

**Summary:** 760 values checked, 0 mismatched: 60 in the first table, 696 cells of the six numeric report tables,
4 PCA percentages. GSEA counts are checked against the committed tables; GSEA itself was not rerun.

## Numbers in text, KPIs and summaries

| Source | Statement | Published | Recomputed | Match |
|---|---|---|---|---|
| report | KPI samples | 8 | 8 | yes |
| report | KPI proteins tested | 5200 | 5200 | yes |
| report | KPI up in ACT | 29 | 29 | yes |
| report | KPI down in ACT | 9 | 9 | yes |
| report | KPI robust calls | 20 | 20 | yes |
| report | KPI DE calls | 38 | 38 | yes |
| report | KPI GSEA GO | 104 | 104 | yes |
| report | KPI GSEA KEGG | 12 | 12 | yes |
| report | Study design: Sham samples | 4 | 4 | yes |
| report | Study design: ACT samples | 4 | 4 | yes |
| report | Input: protein groups | 5514 | 5514 | yes |
| report | Input: pass filter | 5200 | 5200 | yes |
| report | DE: FDR < 0.05 proteins | 0 | 0 | yes |
| report | DE: expected by chance below P < 0.01 | 52 | 52 | yes |
| report | DE: text total / up / down | 38/29/9 | 38/29/9 | yes |
| report | Sensitivity: r | 0.655 | 0.655 | yes |
| report | Sensitivity: calls that do not hold | 18 | 18 | yes |
| report | Sensitivity: no estimate without imputation | 4 | 4 | yes |
| report | GO enriched in ACT | 79 | 79 | yes |
| report | GO enriched in Sham | 25 | 25 | yes |
| report | KEGG enriched in ACT | 12 | 12 | yes |
| report | KEGG enriched in Sham | 0 | 0 | yes |
| report | ORA: set sizes up / down | 29/9 | 29/9 | yes |
| report | ORA: significant terms | 0 | 0 | yes |
| README.md | protein groups | 5514 | 5514 | yes |
| README.md | tested | 5200 | 5200 | yes |
| README.md | pass FDR | 0 | 0 | yes |
| README.md | up | 29 | 29 | yes |
| README.md | down | 9 | 9 | yes |
| README.md | robust of 38 | 20/38 | 20/38 | yes |
| README.md | GO terms | 104 | 104 | yes |
| README.md | KEGG pathways | 12 | 12 | yes |
| README.md | n per group | 4/4 | 4/4 | yes |
| README.md | in ACT: mitochondrial inner membrane, oxidative phosphorylation | NES > 0 | NES > 0 | yes |
| README.md | in ACT: ribosome, translation at synapse | NES > 0 | NES > 0 | yes |
| README.md | in ACT: G protein activity | NES > 0 | NES > 0 | yes |
| README.md | in ACT: neurodegeneration (KEGG mmu05022) | NES > 0 | NES > 0 | yes |
| README.md | lower in ACT: chromatin organization / binding | NES < 0 | NES < 0 | yes |
| CLAUDE.md | proteins in processed.csv | 5514 | 5514 | yes |
| CLAUDE.md | columns of processed.csv | 14 | 14 | yes |
| report | Table 1 / run_summary missing Sham_1 | 1059 | 1059 | yes |
| report | Table 1 / run_summary missing Sham_2 | 1190 | 1190 | yes |
| report | Table 1 / run_summary missing Sham_3 | 208 | 208 | yes |
| report | Table 1 / run_summary missing Sham_4 | 276 | 276 | yes |
| report | Table 1 / run_summary missing ACT_1 | 967 | 967 | yes |
| report | Table 1 / run_summary missing ACT_2 | 575 | 575 | yes |
| report | Table 1 / run_summary missing ACT_3 | 215 | 215 | yes |
| report | Table 1 / run_summary missing ACT_4 | 320 | 320 | yes |
| run_summary.csv | n_up | 29 | 29 | yes |
| run_summary.csv | n_down | 9 | 9 | yes |
| run_summary.csv | n_robust_noimp | 20 | 20 | yes |
| run_summary.csv | proteins_input | 5514 | 5514 | yes |
| run_summary.csv | proteins_filtered | 5200 | 5200 | yes |
| run_summary.csv | cor_logfc_imp_noimp | 0.655 | 0.655 | yes |
| run_summary.csv | n_gsea_go | 104 | 104 | yes |
| run_summary.csv | n_gsea_kegg | 12 | 12 | yes |
| ACT_vs_Sham_limma_DE.csv | rows and proteins equal to the calls | True | True | yes |
| ACT_vs_Sham_limma_all.csv | status column equal to P and logFC rule | True | True | yes |
| ACT_vs_Sham_limma_all.csv | robust_noimp equal to rule | True | True | yes |
| ACT_vs_Sham_limma_all.csv | adj.P.Val equal to BH of P.Value | True | True | yes |

## PCA

| Source | Statement | Published | Recomputed (seed 42) | Match |
|---|---|---|---|---|
| report | Variance after batch correction, PC1 to PC4 | 27.4, 22.4, 20.7, 12 | 27.4, 22.4, 20.7, 12.0 | yes (4 values) |
| report | "Without correction the batch is the largest source of variation" | no number shown | PC1 = 34.0%; batch explains 84% of PC1, group 4% | statement supported; ACT_2 is intermediate |

## Report tables, cell by cell

| Table | Rows | Cells | Mismatched |
|---|---|---|---|
| 1 Proteins quantified per sample | 8 | 40 | 0 |
| 2 Up in ACT | 29 | 261 | 0 |
| 3 Down in ACT | 9 | 81 | 0 |
| 4 Calls that do not hold without imputation | 18 | 144 | 0 |
| 5 Top GO terms | 20 | 120 | 0 |
| 6 Top KEGG pathways | 10 | 50 | 0 |

## Versions and text facts (not counted above)

| Source | Statement | Checked against | Match |
|---|---|---|---|
| README | R 4.5.3, limma 3.68.5, clusterProfiler 4.18.4 | pin file and sessionInfo.txt | yes |
| README, report | authors, title, volume, article number, DOI, PMID | Crossref and PubMed | yes |
| README, report | 4-month-old female C57BL/6, n = 4, about four weeks after chemotherapy | article, sections 4.8.1 and methods | yes |
| CLAUDE.md | "No PRIDE accession is known" | article section 4.8.2 and PRIDE | **no**: PXD017271 (REP-001) |
| CLAUDE.md | tissue collected "after the Morris water maze" | article section 4.8.1 | **not supported** (REP-007) |
| CLAUDE.md | model `~ 0 + group`; GSEA on "ranked logFC list" | R script lines 174 and 323 | **no** (REP-007) |
| CLAUDE.md, report.py:13 | `html_report.py` in sync with / identical to bulk-rna-seq | diff of the two files | **no** (REP-005) |
