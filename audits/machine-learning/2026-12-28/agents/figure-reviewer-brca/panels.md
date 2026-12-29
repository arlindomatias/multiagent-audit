# Panel inventory, brca_tumor_normal_classification

| Figure | Content | Action |
|---|---|---|
| 1 | Heatmap, top 100 | Redraw: colour bar, label-selection note |
| 2 | Model comparison, 8 metrics | Keep; Wilson intervals, n, axis labels |
| 3 | ROC | Drop |
| 4 | Calibration, 12 facets | Replace with P(Tumor) by class, or supplement |
| 5 | Misclassified samples | Keep; most informative figure |
| 6-25 (cm) | 12 confusion matrices | Merge into one 3 x 4 grid, or one FP/FN table |
| 6-25 (genes) | 8 gene plots | Merge into one gene x model dot matrix; fix RF axis |
| 26, 27 | Clusplots | Merge into one PCA plot; redo genes without labels |
| 28 | Reactome dotplot | Redraw with readable labels |
| 29 | Enrichment map | Drop |
| 30 | Copy-number burden | Keep; add n |

No file is orphaned.

## One-page summary panel

- A. Split sizes: train 771 Tumor / 78 Normal, test 329 / 34.
- B. FP out of 34 and FN out of 329 per model, as dots with Wilson intervals.
- C. Figure 5.
- D. Genes selected by at least three models, direction of expression beside model weight sign.
