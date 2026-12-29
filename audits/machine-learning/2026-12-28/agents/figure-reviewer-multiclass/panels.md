# Panels: multiclass_cancer_classification

No model or preprocessing step changes. These are presentation changes only.

## Merge

- Six confusion matrices into one 2 x 3 panel, exploratory models on the second row.
- Three per-class bar charts into one dot plot, three rows. State n per class.

## Redraw

- Probability histograms: one figure, small panels per model.
- MLP history: log y axis.

## Drop or replace by a table

- ROC and precision-recall curves: AUC and AP table.
- Calibration: Brier score or log loss table.

## One-page summary panel

1. Samples per class and partition.
2. Macro F1 per model, confirmatory and exploratory separated.
3. MLP minus logistic difference with its bootstrap interval.
4. Confusion matrices of logistic and MLP.
