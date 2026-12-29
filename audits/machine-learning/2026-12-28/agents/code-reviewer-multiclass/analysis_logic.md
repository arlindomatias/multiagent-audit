# What the code does

1. Load (`data.py`): verify SHA-256 of `data.csv` and `labels.csv`, unique IDs, equal ID sets, shape 801 x 20,531, numeric and finite values, five classes. Labels follow matrix order. No log transform, no filter.
2. Split (`make_splits.py`): stratified 70 / 30, then the 30 halved, seed 42. 560 / 120 / 121. No patient or batch grouping.
3. Preprocess: on training rows, population variance, top 1,000 (stable order for ties), then `StandardScaler`.
4. Train (`train.py`, train and validation only). Score is validation macro F1 of arg-max. Winner is the first grid entry with the strictly highest score. No refit on train plus validation.
   - logistic: C 0.01, 0.1, 1, 10.
   - MLP: rates 0.001, 0.0003; early stopping on outer validation loss, patience 12, best weights.
   - SVM: 4 linear then 3 RBF, `probability=True`. Labels are arg-max of Platt probabilities, not `SVC.predict`.
   - forest: 6 depth and leaf pairs, 500 trees.
   - PCA 50 and autoencoder 50: fitted on training; reduced features standardized on training; logistic on C grid. Autoencoder epoch chosen on an internal stratified 10 per cent of training, then refit on all training.
5. Evaluate: arg-max on 121 test samples; accuracy, macro F1, per class metrics (`zero_division=0`), confusion matrix.
6. Contrast: MLP minus logistic macro F1, 2,000 paired resamples within class, seed 42, percentile 95 per cent interval, fixed models.
7. Tables copy the JSON records. Figures reload artifacts and recompute probabilities; confusion and bar charts read the JSON metrics.

## Differences from documents

- Extension and reduction stages are not ordered after the initial test release in the DAG. Only `payload["exploratory_only"]` and prose mark them.
- Report says every training rule verifies the digests. True for training; evaluation does not (COD-201).
