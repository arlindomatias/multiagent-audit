# Missing analyses, ranked

Effort is for a person who knows the repository: S = hours, M = a day or two, L = a week or more.

| # | Analysis | Why it matters here | Effort | Sketch |
|---|---|---|---|---|
| 1 | Label-split null for calls and GSEA | Shows that 38 calls and 104 terms are at chance level (SCI-001, SCI-002) | S | Loop over the 18 batch-balanced splits; table and one figure. See `checks/03` |
| 2 | Mass diagnostic and corrected sensitivity | The largest artefact in the data, invisible in the report | S | logFC against log10 mass, per-sample slopes, loess per sample on complete proteins. See `checks/01`, `02` |
| 3 | camera or fry as the main set test | Preranked GSEA ignores correlation between proteins | S | `camera(M, idx, ~ group + batch, inter.gene.cor = NA)`; GSEA as description only |
| 4 | Complete-protein centring and observed-value limma | Removes the detection artefact and the single random draw | S | `~ group + batch`, proteins with >= 6 of 8 values; multiple imputation as sensitivity |
| 5 | Detectable effect and Limitations section | "No hit" must not be read as "no effect" | S | See the last block of `checks/04` |
| 6 | Batch-level weights as sensitivity | Batch 1 has twice the variance | S | `arrayWeights(M, design, var.group = batch)` |
| 7 | Slice-level check of the gel explanation | Only way to test the cause of the mass trend | M | Search output in PXD017271, protein mass against slice, per lane. Large download: ask the user first |
| 8 | New search with MaxLFQ from PXD017271 | LFQ suits comparisons between samples better than raw iBAQ | L | About 84 GB (data-auditor). It cannot add animals, and may not remove lane effects |
| 9 | Direction check of a few sets against the hippocampal RNA-seq | Independent data, the only route to support the chromatin hypothesis | M | Define the sets before looking; use the audited bulk-rna-seq results |

## Not worth doing
- More GSEA tools, ORA on the 38 proteins, networks (STRING) or WGCNA: n = 8 and no reliable list to feed them.
- Tuning imputation parameters to gain calls.
- Detection (presence/absence) tests: the smallest possible P is 0.029 per protein.
- Surrogate variables (SVA, RUV): 5 residual df cannot pay for them.
- Full permutation P values per protein: the smallest possible value is 0.056.
