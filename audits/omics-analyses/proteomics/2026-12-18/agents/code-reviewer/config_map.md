# Config map

`R` = `scripts/ACT_mcelroy_limma_ijms730741.R`, `py` = `scripts/report.py`.

| Key | Read by | Effect |
|---|---|---|
| `dataset` | nothing | **Unread** |
| `title` | R:252, Snakefile (`subtitle`) | Volcano title, report subtitle |
| `groups.reference`, `groups.treatment` | py:18 | **Report text only.** R hard-codes Sham/ACT (R:77, 90, 176, 183-184) |
| `groups.colors` | R:40 | Boxplot, PCA, heatmap annotation |
| `data.raw_xlsx`, `data.processed` | Snakefile; R:75 | Paths |
| `results_dir`, `plots_dir` | Snakefile, R:34-35, py | Paths; the output list in py:251-258 is hard-coded |
| `reports_dir` | Snakefile, R:401-402 | Path |
| `seed` | R:37, R:329 | Imputation, GO GSEA; KEGG GSEA only indirectly |
| `preprocessing.min_valid_per_group` | R:106, py:84 | Filter |
| `preprocessing.impute_shift`, `impute_width` | R:124-125, py:86 | Imputation |
| `de.fdr_cutoff`, `nominal_cutoff`, `logfc_cutoff` | R:70-72, py | Calls and robust flag |
| `enrichment.min_gs_size`, `max_gs_size` | R:331, 359 | GSEA only; ORA uses the package defaults (also 10/500) |
| `enrichment.pvalue_cutoff` | R:332, 360, 379; py:57 | GSEA and ORA |
| `enrichment.run_kegg` | R:357 | Switches KEGG off but does not delete older KEGG files |

Hard-coded in R: batch rule (R:91), model (R:174), `trend = TRUE` (R:179), fixed palette for calls (R:242, 303), ORA
ontology BP (R:378), organism `mmu` (R:358), ORA q-value cutoff 0.2 (default), number of categories shown.
Hard-coded in the report: "Replicates 1-2 have many more missing values" (py:102), "the batch is the largest source of
variation" (py:123), "This is where the clearest signal of this dataset is" (py:197-198), batch rule (py:51).

Rerun test (dry-run on a copy after `--touch`): changing `seed` reruns limma_analysis and report; changing
`env/limma.yaml` reruns **only the report** without `--use-conda`; deleting or changing `gsea_KEGG.csv` or an
enrichment plot reruns **nothing**.
