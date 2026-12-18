# What the code does (commit a5f4aa4)

`R` = `scripts/ACT_mcelroy_limma_ijms730741.R`. Numbers come from the committed tables or from `checks/`.

## 1. Input (`scripts/prepare.sh`)
- Lines 20-27 read sheet "Table S1", skip two rows, take the third as header and keep columns 1-14 **by position**.
- Lines 28-29 rename columns 7-14 from their own header ("iBAQ 100" -> `Sham_1`, "iBAQ 200" -> `ACT_1`). Labels
  therefore follow the header, not the position. Columns 1-6 are not checked.
- Lines 33-35 drop only rows with an empty protein id. There is no contaminant, reverse or only-by-site filter; the
  workbook has no such flag columns. No `CON__`/`REV__` ids exist. Serum albumin (`Alb`) and `Krt76` are present.
- Output: 5,514 rows, unique protein ids, one id per row, one symbol or none (61 blank). All eight iBAQ columns equal
  the workbook, and a rerun of the script is byte-identical.

## 2. Annotation and metadata
- R:81 keeps the text before the first `;` of `Gene names`. No row contains `;`, so this does nothing here.
- R:90 hard-codes the levels Sham, ACT. R:91 defines batch as replicate number <= 2 (B1) or > 2 (B2): an inference
  from detection depth, not a recorded batch. Design: 2 Sham + 2 ACT in each batch.

## 3. Order of the pre-processing
1. R:97-98: 0 -> NA, log2.
2. R:104-107: filter, >= 3 valid values in at least one group. 5,514 -> 5,200. Batch is not considered.
3. R:111-112: subtract (sample median - median of the 8 sample medians). Each sample median uses **that sample's own
   detected proteins**, so it depends on how many low-abundance proteins were detected (COD-001).
4. R:116-125: imputation, after filter and normalisation, before batch handling. Every remaining NA is replaced,
   whatever its pattern: 3,272 of 41,600 values (7.9%) in 1,604 proteins; 3,596 proteins are complete. For column j,
   draws are N(mean_j - 1.8 SD_j, 0.3 SD_j), with mean and SD of the observed normalised values of that sample.
5. R:154-155: `removeBatchEffect` on the **imputed** matrix, group protected. Used only by PCA and heatmap.

## 4. Model
- R:174-179: `~ 0 + group + batch` on the imputed, not batch-corrected matrix; contrast ACT - Sham;
  `eBayes(trend = TRUE)`, `robust = FALSE`. 5 residual df. Positive logFC = higher in ACT (direction verified by refit).
- Imputed values count as observed: no weights and no loss of df.
- R:181-185 joins by unique protein id; 5,200 rows in and out.

## 5. Calls
- R:188: the FDR criterion is used if any protein has FDR < 0.05 **and** |logFC| > 0.5. Otherwise P < 0.01 and
  |logFC| > 0.5. README and report say "if no protein passes FDR", which ignores the fold-change part.
- This run: fallback. Minimum FDR 0.653; 38 proteins with P < 0.01, all with |logFC| > 0.5; 29 up, 9 down.
- The same `status` column feeds tables, volcano, MD plot, heatmap, ORA and report.

## 6. No-imputation sensitivity and "robust"
- R:203-205: same design and contrast on the normalised matrix with NA. Same filter, normalisation and batch term.
- `robust_noimp` (R:213-214) = called in the main fit, and in this fit P < 0.01, |logFC| > 0.5 and same sign.
- For a protein without missing values both fits see identical data; only the empirical Bayes prior differs. 20 of the
  38 calls are such proteins (17 "robust"). Of the 18 calls with imputed values, 3 are "robust" (COD-002).
- `contrasts.fit` is approximate here, because the design is not orthogonal and values are missing (COD-004).
- 20 proteins have no estimate (NA); 4 of them are DE calls.
- The report does not mention the reverse: 23 proteins pass the same cutoffs only without imputation, and `Antkmt`
  has FDR 0.0485 there.

## 7. GSEA
- R:316-319: SYMBOL -> ENTREZID with org.Mm.eg.db 3.22.0. 5,200 proteins; 57 blank symbols; 154 symbols unmapped
  (one is the DE protein `Fam49b`); 4,989 proteins map to 4,850 genes.
- Duplicates: the protein with the **smallest P** represents the gene (123 genes; 54 have proteins of opposite sign).
- R:323: ranking = sign(logFC) x -log10(P). README and report agree. **CLAUDE.md section 7 says "ranked logFC list"**,
  which is not what runs.
- No ties. 2,857 positive and 1,993 negative values.
- R:330-332: gseGO, BP + CC + MF together, BH over all, sizes 10-500, eps 0. Only terms with padj <= 0.05 are saved, so
  the number of tested terms is not recorded. fgsea could not compute P for 46 terms; they are dropped silently.
- R:358-360: gseKEGG, live KEGG annotation, same list, default BH.

## 8. Seed
- R:37 `set.seed(cfg$seed)` controls the imputation; R:329 reseeds before gseGO.
- gseGO runs with `seed = FALSE`, so the DOSE `seed = TRUE` problem does not apply: fgsea uses the R stream set at R:329.
- gseKEGG is **not** reseeded. It uses the stream left by gseGO and the GO plots, so it is reproducible only if that
  code does not change. Reseeding with 42 right before it gives 14 pathways, not 12 (COD-006).
- Imputed values depend on row order as well as on the seed.

## 9. ORA
- R:375-379: enrichGO BP for up and down; universe = the 4,850 mapped genes. clusterProfiler also restricts the
  background to genes with a BP annotation (4,741). 28 up and 8 down genes enter. Set sizes (10/500) and q-value cutoff (0.2) are package defaults, not config.
- `n_ora` = 0: no term passes, confirmed by the warning "No enrichment found in any of gene cluster".

## 10. Report
- `report.py` reads the tables and recomputes counts. KEGG and ORA tables are read by fixed path, outside the
  Snakemake inputs (lines 31-32), and shown whenever the files exist (COD-005).
