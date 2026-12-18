# Figures: keep, redraw, merge or drop

These are proposals; nothing was changed in the repository.

| Figure | Proposal | Reason |
|---|---|---|
| density_preprocessing | Redraw | Group colours, line type for batch (VIS-013) |
| boxplot_normalized | Drop or move to an appendix | Equal medians are forced by the centering; the density plot shows more |
| pca | Keep, add reading | No group separation; B1 more spread (VIS-007) |
| volcano | Redraw | Exploratory subtitle, y limit, shape for imputed calls, label rule (VIS-001, 005) |
| md_plot | Redraw | Down must be blue (VIS-006) |
| heatmap_DE | Redraw | Title, selection note, imputed marker, missing name (VIS-001, 010) |
| pvalue_histogram | Redraw | Keep raw P with a line at the flat expectation (104 per bin); drop the FDR half and give the minimum FDR in the text |
| qq_t | Merge with the histogram | Same question; add the reading (VIS-003) |
| sa_plot | Keep | Correct the title (VIS-014) |
| sensitivity_imputation_logFC | Redraw as two panels | Complete proteins and proteins with imputed values (VIS-002) |
| gsea_GO_dotplot | Keep | Define GeneRatio, neutral direction names (VIS-011) |
| gsea_GO_ridgeplot | Drop | Core proteins only; repeats the dotplot terms |
| gsea_GO_emapplot | Redraw | Colour by NES (VIS-009) |
| gsea_GO_top1 | Drop or move to an appendix | One term, already in the table |
| gsea_KEGG_dotplot | Merge with the GO dotplot or show all 12 | 10 of 12 shown, one direction |

## One-page summary panel

Title: "ACT vs Sham, hippocampus, n = 4 per group: no protein passes FDR < 0.05".

- **A. PCA**, batch-corrected (stated), colour = group, shape = batch.
- **B. Raw P histogram** with the flat expectation; note "P < 0.01: 38 observed, 52 expected".
- **C. Volcano**, subtitle "exploratory, unadjusted P < 0.01"; filled points = no imputed value, open points = imputed.
- **D. Sensitivity**, only proteins with imputed values: r = 0.462; 3 of 18 such calls hold.
- **E. GSEA**, NES bars for a few non-redundant terms in both directions, subject to statistics-reviewer's result.

The heatmap is left out because its separation follows from the selection of proteins.
