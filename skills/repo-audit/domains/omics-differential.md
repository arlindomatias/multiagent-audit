# Domain: differential omics (bulk RNA-seq, microarray, miRNA, proteomics)

Lessons from the `bulk-rna-seq` audit of 2026-12-14 (AUD numbers refer to it). Hypotheses to test, not findings.

- **Gene-set tests:** preranked GSEA treats genes as independent. Compare with label permutation and with a
  correlation-aware test (camera, fry) (AUD-02).
- **Composition:** score markers of neighbouring tissues, blood and cell types; compare groups; refit with the
  score as a covariate; check the correlation within one group (AUD-01, 14, 15, 16).
- **Quality axes:** mitochondrial or ribosomal share, depth, detected features against PC1 (AUD-03).
- **Fallback to unadjusted p** when nothing passes FDR: exploratory lists read as results (AUD-24).
- **Identifiers:** Excel dates, outdated symbols, duplicates (AUD-18, 19).
- **STRING:** edges returned twice; the background must be the tested features (AUD-06).
- **Figures:** adjusted p-values in the "p-value histogram", MA mask without the fold-change cut, reversed
  colours in cnet plots, ridge axis (AUD-08 to 11).
- **Seed:** `seed = TRUE` in clusterProfiler/DOSE does not use the config seed (AUD-20).

Proteomics: missing not at random and the effect of imputation on calls (repeat over several seeds); iBAQ, LFQ or
TMT suitability; protein groups with several genes; batch in the model and not only in the plots.
Microarray: normalisation, duplicate spots, probes per gene, dye effects, common reference.
miRNA: haemolysis markers in plasma, few expressed features and normalisation, pairing, bias of target enrichment
towards well-studied genes.
Meta-analysis: permutation null, small-k inference, dominance by one study, direction of overlap (AUD-04, 12, 13).
