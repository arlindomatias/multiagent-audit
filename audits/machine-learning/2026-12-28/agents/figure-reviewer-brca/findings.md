[VIS-001] Agent: figure-reviewer-brca | Severity: High | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared scripts/classification/06_clustering.R, 03_feature_selection.R, report.py
Location: plots/clustering/{kmeans,pam}_clusplot.png (report Figures 26, 27); plots/feature_selection/heatmap_top_genes.png (Figure 1); report section "Clustering"
Description: A reader would be misled. The section says "Clustering is unsupervised" and reports 95.9% and 96.9% agreement, next to figures that show two well separated groups. The 100 genes were chosen with the Tumor/Normal labels (COD-001). Neither clustering caption says so. The clusplots' "71.31 % of the point variability" also refers to those selected genes. The heatmap column dendrogram separates the classes for the same reason, and its title and caption do not say the genes were chosen with the labels of the plotted samples. The warning is elsewhere: the Feature selection text and a Limitations line saying "descriptive", not "inflated".
Evidence: 06_clustering.R reads top_genes_full_cohort.tsv; 03_feature_selection.R:14 ranks with samples$class. COD-001: agreement drops to 75.7% / 74.8% with label-free genes.
Recommendation: Pick genes without labels. Otherwise add to captions 1, 26 and 27: "Genes selected using the class labels; separation is expected by construction", and drop "unsupervised".
Related: COD-001

[VIS-002] Agent: figure-reviewer-brca | Severity: High | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R, report.py
Location: plots/classification/model_comparison.png, panels Specificity, Balanced accuracy, MCC (report Figure 2); interval table above it
Description: Eight of 12 models show specificity 1.000 with a zero-width interval. This reads as certainty, but it rests on 34 test normals. A bootstrap cannot produce an error that was not observed. The same eight get very narrow balanced accuracy intervals, while the four models with one normal error get intervals three to ten times wider. The groups differ by one Normal sample. The figure gives no n.
Evidence: checks/vis_numbers.py. knn_k1 specificity [1.000, 1.000], Wilson lower bound 0.898 (model_comparison.tsv). Balanced accuracy knn_k1 [0.995, 1.000] against knn_k5 [0.948, 1.000].
Recommendation: Draw Wilson intervals for sensitivity and specificity. State in the caption "34 Normal, 329 Tumor test samples" and that bootstrap intervals collapse when no error occurs.

[VIS-003] Agent: figure-reviewer-brca | Severity: Medium | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared models/random_forest.R
Location: plots/classification/rf_genes.png, rf_balanced_genes.png (Figures 10, 12); tables below them
Description: The axis says "Mean decrease in accuracy" and runs to 11. An accuracy decrease cannot exceed 1. The plotted value is the scaled score (mean decrease divided by its standard error). Captions repeat only "weight".
Evidence: maximum weight 11.04 (rf), 8.55 (rf_balanced); raw value for FIGF is 0.0129 (COD-004).
Recommendation: Relabel "Scaled permutation importance (z)" or plot scale = FALSE.
Related: COD-004

[VIS-004] Agent: figure-reviewer-brca | Severity: Medium | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 03_feature_selection.R
Location: plots/feature_selection/heatmap_top_genes.png; 03_feature_selection.R:38
Description: There is no colour key. The reader cannot tell whether red is high or low, or that the scale is -3 to 3. The legend shows only the class bar, where red means Tumor. The clustering distance and linkage (Euclidean, complete, the heatmap() defaults) are not stated.
Evidence: image; heatmap() call draws no key; caption "row z-scores clipped to ±3".
Recommendation: Add a colour bar, and name distance and linkage in the caption.

[VIS-005] Agent: figure-reviewer-brca | Severity: Medium | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 07_enrichment.R
Location: plots/enrichment/reactome_dotplot.png, reactome_emapplot.png (Figures 28, 29)
Description: The dotplot's wrapped pathway names print over each other; about eight of 20 rows cannot be read reliably. The enrichment map is a near-complete graph with labels over nodes and edges, so it shows only that the pathways share genes.
Evidence: images, for example "Resolution of Sister Chromatid Cohesion" over "Activation of APC/C". The 23 rows are readable only in the collapsed table.
Recommendation: Wrap wider or increase height in the dotplot. Drop the enrichment map.

[VIS-006] Agent: figure-reviewer-brca | Severity: Medium | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R
Location: plots/classification/roc_curves.png (Figure 3)
Description: Twelve curves lie on top of each other along the top left corner, so only the last drawn is visible. The colours are not distinguishable or colour-blind safe. The figure names no positive class and gives no class counts. "AUC 1.000" for knn_k5 and svm_linear is rounding of 0.9998 and 0.9999. The chance line is drawn.
Evidence: image; model_comparison.tsv auc.
Recommendation: Drop the figure; the AUC panel of Figure 2 carries the information. If kept, add "positive = Tumor (329), Normal 34" and print four decimals.

[VIS-007] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 06_clustering.R
Location: plots/clustering/*_clusplot.png
Description: Point shape encodes the cluster, but no legend says so; the legend draws circles for both classes. Cluster numbers are arbitrary, so triangles mean the mostly Tumor cluster in k-means and the mostly Normal cluster in PAM. The two figures look alike but use opposite shapes and ellipse numbers.
Evidence: images; kmeans_contingency.tsv cluster 2 = 1051 Tumor; pam_contingency.tsv cluster 2 = 111 Normal.
Recommendation: Add a shape legend and order clusters by class.

[VIS-008] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared 04_classification.R
Location: plots/classification/svm_linear_genes.png (Figure 18); all signed gene plots
Description: "Favors Tumor/Normal" is the sign of a multivariate weight, not the direction of expression. In svm_linear, PYCR1 and UBE2T "favor Normal" although higher in tumours, and APOB "favors Tumor" although much lower. A reader can take these as down- or up-regulation, or as markers. The captions give no caveat.
Evidence: checks/vis_numbers.py. PYCR1 weight -0.148, log2FC +2.53; UBE2T -0.138, +3.12; APOB +0.102, -5.05.
Recommendation: Caption: "Sign of the model weight given the other genes; not expression direction and not evidence of a biomarker."

[VIS-009] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 07_enrichment.R, report.py
Location: Figures 28, 29 and section "Reactome enrichment"
Description: Captions do not say that the input mixes 35 up and 65 down genes from a label-selected, full-cohort list. They also do not name the test or correction; only the section text does. The GeneRatio denominator is 66, not 100, and this is not explained.
Evidence: report section text; reactome.tsv GeneRatio x/66.
Recommendation: Put input, direction, universe, test and correction in the caption.

[VIS-010] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared report.py
Location: report section "Misclassified samples", text above Figure 5
Description: "One example is a tumor sample with much normal tissue" reads as a finding about the sample missed by all models. No figure or table shows its tissue composition. The sentence is fixed text.
Evidence: scripts/classification/report.py:258; results/ holds no purity value.
Recommendation: Say "could be", without the example as fact.
Related: COD-010

[VIS-011] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 08_copy_number.R
Location: plots/copy_number/fraction_genome_altered.png (Figure 30)
Description: No group sizes. The metastasis box (n = 7) looks as solid as the primary tumour box (n = 1,080). Groups are in alphabetical order, which splits the two normal types. The blue Normal boxes are flat and never visible.
Evidence: checks/vis_numbers.py: n = 1080, 7, 979, 133.
Recommendation: Add n to the axis labels and order normals together.

[VIS-012] Agent: figure-reviewer-brca | Severity: Low | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R
Location: plots/classification/calibration.png (Figure 4)
Description: Most middle points are single samples with observed share 0 or 1 and no interval. They look like severe miscalibration but carry almost no information. The size legend helps only partly.
Evidence: image; 10 bins over 363 samples with most predictions at 0 or 1.
Recommendation: Replace with a strip plot of P(Tumor) by true class, or state this in the caption. Brier scores are already in Figure 2.

[VIS-013] Agent: figure-reviewer-brca | Severity: Cosmetic | Confidence: High
Category: visual
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R, html_report.py
Location: Figure 2 axes; Figure 5; all <img alt>
Description: Facet axis labels collide ("1.000.900"). Each facet has its own zoomed range (specificity 0.90 to 1, ROC AUC 0.986 to 1), which the caption does not say. Figure 5 uses red for "Wrong" while red means Tumor elsewhere. Alt text is the file name.

## Checks that found no problem

- All 30 files in plots/ are generated by a rule and embedded byte for byte in report.html. None is unused (checks/vis_numbers.py).
- 12 confusion matrices match the prediction files; titles match model_comparison.tsv. Each shows counts with colour as share of the actual class, so the 34 normals are visible.
- No figure shows plain accuracy.
- Spot checks match tables: Figure 5 cell values and red/green calls against the tables' error lists; knn_k1_all_genes and dlda calibration low bins (4/38, 8/42); dotplot G2/M 9/66; 23 nodes in the enrichment map for 23 pathways; copy-number medians.
- Class colours agree across heatmap, clusplots, gene plots and copy number.
- Figure 2 uses dots, not bars, so non-zero axis origins do not exaggerate bar lengths.
- Figure 1 caption states the balanced column subset and clipping; sample annotation is legible.
- Gene plot bar counts agree with the reported non-zero counts (pamr 7, xgboost 20).
- Reactome universe and BH correction are stated in the section text.
- No volcano or MA plot exists.
- No figure or caption claims a diagnostic use or a cause.

## Not checked

- Figures were not regenerated from code; no pipeline was run.
- Gene-plot bar values were not compared one by one with the gene tables.
- Heatmap z-scores were not recomputed from expression.rds.
- Rendering of report.html in a browser, including print and narrow screens.
- A colour-blindness simulation was not run.

## Hand-offs

- statistics-reviewer-brca: VIS-002. Is a zero-error bootstrap interval acceptable for specificity, balanced accuracy and MCC? Also PR AUC for Normal has no chance reference in Figure 2.
- code-reviewer-brca: none beyond COD-001 and COD-004.
- data-auditor: copy-number cohort (2,199 samples) is not matched to the 1,212 expression samples; check repeats per participant.
- reproducibility-checker: none.
