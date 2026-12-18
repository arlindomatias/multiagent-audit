# figure-reviewer findings: figures and reports (VIS)

Commit a5f4aa4. All 15 figures in `plots/` were opened; the copies embedded in `reports/report.html` are byte-identical.
Script outputs are next to the scripts in `checks/` (`*.out.txt`). Line numbers: R = `scripts/ACT_mcelroy_limma_ijms730741.R`.

[VIS-001] Agent: figure-reviewer | Severity: High | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: reports/report.html KPI row, section "Differential abundance", Figures 4-6, Tables 2-4; scripts/report.py:63-70, 134-152; R:246-279
Description: The 38 calls are no more than chance level, but the report presents them as results. The word "exploratory" appears once in the whole report, in one paragraph. The KPI row ("29 up in ACT", "9 down in ACT", "DE calls robust"), the volcano, the heatmap title ("DE proteins"), its caption ("Differentially abundant proteins") and the tables carry no such mark. The paragraph says about 52 proteins are expected below P < 0.01 by chance, but not that only 38 were observed. It also does not say that a heatmap of proteins selected for a group difference always separates the groups.
Evidence: `check_tables_report.py`: P < 0.01 observed 38, expected 52; minimum FDR 0.653. `check_model_figures.R`: the same model with samples relabelled, balanced inside each batch, gives 10 to 56 calls (median 25); 7 of 17 false labellings give 38 or more. The heatmap separates the groups in every one, and 16 of 17 have a wider gap than the real heatmap. `checks/relabelled_heatmap.png` shows a false labelling with 44 "calls" and a clean separation.
Recommendation: State observed against expected (38 vs 52) and the relabelling result next to the KPIs. Rename the calls to "exploratory candidates (P < 0.01, none pass FDR)" in KPIs, figure titles and subtitles, captions and tables. Add to the heatmap caption that the separation follows from the selection. Whether to keep the fallback at all is a user decision (it was removed in bulk-rna-seq).
Related: VIS-002, VIS-003

[VIS-002] Agent: figure-reviewer | Severity: High | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: KPI "20 / 38 DE calls robust without imputation"; section "Sensitivity to imputation", Figure 10; scripts/report.py:68, 177-188; R:212-214, 226-233; README "Current results"
Description: The robustness count is mostly true by construction. A protein with no missing value has nothing imputed, so both fits use the same data. Only calls with at least one imputed value are tested by this analysis, and most of those fail. The global correlation of 0.655 hides the same mixture. It is printed without any reading.
Evidence: `check_tables_report.py`: 17 of the 20 "robust" calls have no missing value. Of the 18 calls with a missing value, only 3 hold (Cdh8, Fam151b, Btf3). Correlation of log2FC: r = 1.000 for the 3,596 complete proteins (maximum difference 0) and 0.462 for the 1,584 with a missing value and an estimate; 32.8% of these change sign. The plot also omits, without saying so, 20 proteins that have no estimate (4 of them calls). In addition, 3 of the 18 failed calls have no missing value (Slc25a11, Ndufb7, Prxl2a; P = 0.0104 to 0.0147 without imputation): they fail through the shared variance prior, not through imputation, and the text does not explain this.
Recommendation: Report "3 of 18 calls that use imputed values hold; 17 of 20 calls without imputed values hold" in place of 20 / 38, in the KPI, text and README. Give r separately for the two sets. In the figure, separate complete proteins, proteins with imputed values, and calls that hold or fail; state the number not drawn.
Related: VIS-001, VIS-005

[VIS-003] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: section "P-value diagnostics", Figures 7 and 8; scripts/report.py:155-158
Description: The text describes how a good histogram and QQ plot look, but never says how these look. They do not match that description. The histogram uses raw P on the left and BH-adjusted P on the right, both labelled correctly, but has no peak near zero. The QQ plot is shifted upwards in the centre and its tails are shorter than the theoretical ones, so it does not follow the diagonal.
Evidence: First histogram bin (P < 0.02) 108 proteins against 104 expected under a flat distribution; P < 0.05 has 316 against 260. Moderated t: median 0.24 instead of 0, 58.6% positive; quantiles at 1% and 99% are -2.17 and 3.02 against a theoretical +/-2.79. The shift is also present in proteins without missing values (median 0.25), so imputation alone does not explain it. Its cause was not established.
Recommendation: Add a computed reading after the figures: no excess of very small P, a general shift towards ACT, and what this implies for the calls and for GSEA direction.
Related: VIS-001, VIS-004

[VIS-004] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: section "Gene set enrichment (GSEA)", Figures 11-15; scripts/report.py:196-199, 215-220, 233
Description: The report calls GSEA "where the clearest signal of this dataset is" and gives no caveat. The ranking carries the general shift towards ACT shown in VIS-003, and gene permutation treats proteins as independent. Neither point is mentioned beside the figures. Whether the terms survive a better test is a question for statistics-reviewer; the finding here is the missing caveat.
Evidence: The ranked list has the sign imbalance of the t statistics (58.6% positive); 79 of 104 GO terms and 12 of 12 KEGG pathways are positive. Many terms repeat one signal: the three synaptic translation terms have 43 to 44 proteins each and 28 core proteins each.
Recommendation: State the null model and the shift, and adjust the wording "clearest signal" to the outcome of statistics-reviewer's test.
Related: VIS-003, VIS-009

[VIS-005] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: visual
Projects affected: proteomics
Location: plots/volcano.png; R:246-265
Description: The volcano names mainly the calls that fail without imputation, because these have the largest fold changes and the most free space. The figure does not mark imputed or failing calls. The default y limit also leaves more than half of the panel empty and compresses the points.
Evidence: 20 of 38 calls are labelled in the PNG. Of these, 15 fail without imputation and 5 hold; of the 18 unlabelled calls, 15 hold (`check_volcano_labels.out.txt`; labels read by eye). The y axis reaches about 9 while the largest value is 3.9 (P = 1.26e-04).
Recommendation: Set `ylim` near 4.5, use a different shape for calls with imputed values, and label by a stated rule.
Related: VIS-002

[VIS-006] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: bug
Projects affected: proteomics
Location: plots/md_plot.png and .pdf; R:39, 302-303; scripts/report.py:148
Description: Down proteins are green, while the caption says "blue = down" and the convention is #3399FF. Red and green is also a poor pair for colour-blind readers. The colours passed as `col` do not reach the highlighted points; the green is the third colour of the palette set in R:39.
Evidence: Open the figure: 9 green points and a green "Down" legend key. `checks/md_plot_colours.png` compares the current call with `hl.col`, which gives red and blue (limma 3.66.0; the published figure from 3.68.5 shows the same green).
Recommendation: Replace `col =` by `hl.col =` in `plotMD`.
Related: none

[VIS-007] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: section "Quality control", Figure 3; scripts/report.py:109-112, 121-131
Description: The report says replicates of a group "should be close in the PCA" and does not say that they are not. ACT and Sham do not separate, and the plot is dominated by three batch B1 samples far from the rest. The correction removes the batch mean, not the larger spread of B1. The batch correction itself is stated clearly in title, text and caption, and does not create an apparent group separation here.
Evidence: plots/pca.png: ACT_1 at PC1 about 87, Sham_2 at PC2 about -73. Group explains 21%, 12% and 27% of PC1, PC2 and PC3. Mean sample distance is 100.9 within groups and 104.0 between groups. B1 samples hold 65% of the residual sum of squares of the model.
Recommendation: Add the reading: no visible group separation, B1 more variable than B2 after correction.
Related: VIS-001

[VIS-008] Agent: figure-reviewer | Severity: Medium | Confidence: High
Category: docs
Projects affected: proteomics
Location: reports/report.html (whole document); README.md ("See the report for figures, tables and caveats")
Description: The report has no summary of findings and no limitations section. n = 4, the inferred batch, the dependence on imputation, the lack of FDR-significant proteins and the limits of GSEA are scattered or absent.
Evidence: `check_tables_report.py`: the word "limitation" occurs 0 times; the headings go from ORA to the appendix.
Recommendation: Add a short "Main findings" section after the KPIs and "Limitations" before the appendix.
Related: VIS-001, VIS-002, VIS-003, VIS-004

[VIS-009] Agent: figure-reviewer | Severity: Low | Confidence: High
Category: visual
Location: plots/gsea_GO_emapplot.png; R:348; scripts/report.py:219
Description: The map does not show direction. Five of its 30 terms are lower in ACT (chromatin and DNA binding), yet most are red, which means "up" elsewhere; here red means small adjusted P.

[VIS-010] Agent: figure-reviewer | Severity: Low | Confidence: High
Category: visual
Location: plots/heatmap_DE.png; R:271-279
Description: One row has no name: Q8WUR0 (C19orf12 homolog), the call with the most negative log2FC (-4.74). It is also unnamed in the volcano and sensitivity plot. The heatmap does not show that 51 of its 304 cells are imputed. Use the accession when the symbol is empty, and mark rows with imputed values.

[VIS-011] Agent: figure-reviewer | Severity: Low | Confidence: High
Category: docs
Location: plots/gsea_GO_dotplot.png, plots/gsea_KEGG_dotplot.png, plots/gsea_GO_ridgeplot.png; scripts/report.py:215-218, 233
Description: GeneRatio is not defined (core proteins divided by set size). The KEGG figure shows 10 of 12 pathways without saying so. The ridge plot shows core proteins only, so each ridge lies on one side of zero by construction; the caption should say this. "Activated" and "suppressed" overstate a difference in abundance.

[VIS-012] Agent: figure-reviewer | Severity: Low | Confidence: High
Category: visual
Location: scripts/html_report.py:290 (shared with bulk-rna-seq)
Description: The alt text of all 15 images is the file name, so screen readers get no description. Use the caption.

[VIS-013] Agent: figure-reviewer | Severity: Low | Confidence: High
Category: visual
Location: plots/density_preprocessing.png; R:136-137
Description: Eight rainbow colours identify samples, and neither the group colours nor the batch is used, although batch is the pattern to see. Colour by group and use line type for batch.

[VIS-014] Agent: figure-reviewer | Severity: Cosmetic | Confidence: High
Category: visual
Location: plots/sa_plot.png, plots/gsea_GO_top1.png, plots/boxplot_normalized.png
Description: The SA title and caption say residual SD but the axis is its square root. In the GSEA plot the bright green label covers the curve and NES is absent. The boxplot puts ACT before the reference Sham.

## Checks that found no problem

- Counts: the tables hold 29 up, 9 down and 20 robust; the KPIs and text agree. Plot colours use the same `status` column (R:242, 302). The 9 down points were counted by eye in the MD plot; overlapping red points were not counted one by one.
- My refit reproduces the published log2FC and P within 1e-14, so the numbers above refer to the published model.
- Volcano axis and caption say unadjusted P, which is what is plotted. Up is red and down is blue there.
- GSEA: direction, the 10 terms per direction in the dotplot, the 15 ridge terms and the top term agree with the CSV files. The ridge axis is the signed -log10(P) used for ranking.
- The claim that batch dominates before correction is true: PC1 34.0%, with batch explaining 84% of it.
- Batch correction is stated in the title, text or caption of both the PCA and the heatmap.

## Not checked

- Rendering in a browser and on a phone; report text and image tags were read from the HTML.
- PDF versions, except that they come from the same code as the PNGs.
- GSEA was not rerun; its figures were compared with the published tables.
- The relabelled splits still contain any real ACT effect, so they are a guide to chance level and not an exact null.

## Hand-offs

- code-reviewer: `plotMD(col = )` has no effect on highlighted points (VIS-006); empty symbols pass into figure labels (VIS-010).
- data-auditor: Q8WUR0 has no symbol and its name refers to a "C19orf12 homolog", a human-style name; check the annotation. Check also whether the batch rests on anything besides missing values.
- statistics-reviewer: cause of the shift in t (median 0.24, also in complete proteins) and its effect on GSEA; GSEA against label permutation or camera; calls over several imputation seeds; unequal variance between B1 and B2.
- reproducibility-checker: alt text in the shared `html_report.py` affects bulk-rna-seq too (VIS-012).
