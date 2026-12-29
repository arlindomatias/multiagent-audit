[VIS-201] Agent: figure-reviewer-multiclass | Severity: Medium | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/probability_histogram_*.png; scripts/expression_classification/figures.py:275-282; report Figures 17-21
Description: Six filled histograms are drawn on top of each other. Later models cover earlier ones. Logistic regression, the baseline of the main comparison, cannot be seen in any of the five figures. Overlaps also produce colours that are in no legend. A reader cannot compare the models.
Evidence: checks/figure_data.py: logistic bars fully covered by a later model in 26 of 26 nonempty bins. SVM 18 of 30, forest 33 of 51, MLP 7 of 14. No blue bar is visible in the PNGs.
Recommendation: Use one small panel per model, or step outlines, with a log count axis. Stack the five classes into one figure.

[VIS-202] Agent: figure-reviewer-multiclass | Severity: Medium | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/calibration.png; figures.py:237-249; report Figure 16
Description: Points built on one or two samples look as solid as points built on 100. Straight lines join them across empty bins. The plot suggests large, structured miscalibration that the data cannot show. Bin count and bin support appear neither in the figure nor in the caption. The caption only says the curves are unstable.
Evidence: checks/figure_data.py: 10 uniform bins give 152 plotted points. 51 hold 1 sample, 73 hold at most 3, 95 hold fewer than 10. Example: LUAD autoencoder zigzags 0.5, 0.0, 1.0 on bins of 2, 1 and 1 samples.
Recommendation: Drop the figure in favour of a table of Brier score or log loss per model. If kept, plot unconnected points sized by n and state "10 uniform bins, 121 test samples".
Related: VIS-201

[VIS-203] Agent: figure-reviewer-multiclass | Severity: Medium | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/roc_curves.png, plots/precision_recall_curves.png; figures.py:88-102, 130-146; report Figures 14, 15
Description: All curves lie on the frame and on each other. Only the last one drawn shows, so the two figures carry no visual information. AUC 1.000 appears in all 30 legend entries, including two values below 1. Positives per class are not given. The precision-recall panels have no chance line, although the prevalence differs from 0.10 to 0.37.
Evidence: PNGs opened. checks/figure_data.py: LUAD AUC is 0.99952 for MLP and autoencoder, printed as 1.000. The other 28 values are 1.0. Test positives are 45, 12, 22, 21, 21.
Recommendation: Replace both figures with one table of AUC and AP at four decimals, with n per class. The report already explains the rounding in prose.

[VIS-204] Agent: figure-reviewer-multiclass | Severity: Medium | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/model_comparison.png, per_class_*.png, roc_curves.png, precision_recall_curves.png, calibration.png, probability_histogram_*.png; report.py:202, 222
Description: Confirmatory models (logistic, MLP) and exploratory models look identical in every cross-model figure. No label, separator, hatch or caption marks the difference. The autoencoder value is one draw of a nondeterministic fit, and no figure or caption says so. The warning is only in prose, so a saved or skimmed figure ranks six models as equals.
Evidence: model_comparison.png shows six ungrouped bar pairs titled "Model comparison on frozen test set". The caption is "Macro F1 and accuracy across all six models." The nondeterminism first appears under "Limits".
Recommendation: Add a separator and "exploratory" label after MLP, mark the autoencoder as "one run", and repeat both in the captions. No model or preprocessing changes.

[VIS-205] Agent: figure-reviewer-multiclass | Severity: Low | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/*_confusion.png; figures.py:35-55
Description: The six matrices have no title, so none names its model once outside the report. Row totals are not printed. The count 45 is black on dark navy and hard to read. Colour encodes raw counts, so it mostly shows class size.
Evidence: All six PNGs opened.
Recommendation: Add a model title, "(n=45)" row labels and white text on dark cells. One 2 x 3 panel would replace six figures.

[VIS-206] Agent: figure-reviewer-multiclass | Severity: Low | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: plots/mlp_training_history.png; figures.py:161-171
Description: The linear loss axis is set by the first training loss of 0.37. Both curves then lie flat on zero, so the choice of epoch 14 cannot be seen. The "best epoch 14" text sits on the curves and is crossed by its own line. This happens because it is placed at the maximum validation loss, 0.0026.
Evidence: PNG opened. checks/figure_data.py: validation loss range 1.6e-05 to 2.6e-03.
Recommendation: Use a log y axis and put the annotation at the top of the axes.

[VIS-207] Agent: figure-reviewer-multiclass | Severity: Low | Confidence: High
Category: docs
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/generate_figures.py:84-124; scripts/html_report.py, Report.figure with code="auto"
Description: The "Show code" button depends on a block name equal to the file name. Loops define one block, so only the first file name matches. Five confusion matrices lose it except logistic, and so do per-class precision and recall. The histograms pass code=None although a block exists.
Evidence: checks/embedded_and_regenerated.py: no code above Figures 2, 4-7, 11, 12 and 17-21.
Recommendation: In report.py pass code=["logistic_confusion"], code=["per_class_f1"] and code=["probability_histogram_BRCA"] to the sibling figures.

[VIS-208] Agent: figure-reviewer-multiclass | Severity: Low | Confidence: High
Category: visual
Projects affected: multiclass_cancer_classification
Location: figures.py:13-20, 182-183; all cross-model figures
Description: Figures label models "pca" and "autoencoder", while tables say "PCA + logistic" and "Autoencoder + logistic". "pca" is not a classifier. model_comparison.png uses blue and orange for metrics, the colours that mean logistic and MLP elsewhere. Alt text is only the file name.
Evidence: PNGs opened; report.py:13-20; html_report.py, Report.figure alt attribute.
Recommendation: Use the MODEL_NAMES labels and neutral colours for the two metrics.

[VIS-209] Agent: figure-reviewer-multiclass | Severity: Low | Confidence: Medium
Category: docs
Projects affected: multiclass_cancer_classification
Location: plots/top_features_variance.png; report.py:242-246; report Figure 22
Description: The axis says "Variance (training set)" without the expression scale or units. The project records that scale as unresolved. The figure describes feature selection but closes the cross-model results section.
Evidence: reports/data_validation.md:17: "The expression scale requires further investigation".
Recommendation: State "variance of the values as distributed, scale undocumented" in the caption. Move the figure to "Aim, data and splits".

## Checks that found no problem

- The 22 files in plots/ equal the 22 images embedded in report.html, byte for byte. No orphan or unused figure.
- All 22 figures regenerate pixel-identical from the current code and artifacts (checks/embedded_and_regenerated.py).
- Recomputed macro F1 of all six models equals results/model_comparison.tsv.
- All six confusion matrices match results/confusion_matrices.tsv cell by cell, by eye. Axes are labelled "True class" and "Predicted class". Class order is the same everywhere.
- Bar heights and labels in model_comparison.png match the table. Per-class bars match results/per_class_metrics.tsv visually.
- Bar charts start at zero. No metric axis is zoomed.
- ROC panels state one-vs-rest, give AUC per class and draw a chance line.
- Early stopping claim: selected MLP ran 26 epochs, best 14, patience 12.
- Captions on loadings and variance do not claim biological importance. No figure or caption implies clinical or diagnostic use.
- Prose counts agree with figures: MLP misses 1 sample, logistic 2; one COAD error is 8 points of recall.

## Not checked

- The published page was not fetched. Only the local report.html at ef955bd was read.
- report.html was not rendered in a browser. Size at published width was judged from the PNGs and CSS (maximum 860 px).
- Colour-blind safety was not simulated.
- Scree and loading values were not compared with an independent source. No table holds them.
- Known pending figures (learning curves, partition stability, SHAP).

## Hand-offs

- statistics-reviewer-multiclass: the only interval is for MLP minus logistic, and no figure shows it. Check whether per-model intervals are needed beside model_comparison.png. Also judge whether calibration can be assessed at all with these bin counts.
- code-reviewer-multiclass: generate_figures.py:154 picks the MLP history by max validation macro F1. Both candidates tie at 1.0, so it takes the first listed. It matches the selected one today only by order. It should read the selected configuration.
- data-auditor: the expression scale stays undocumented (VIS-209).
