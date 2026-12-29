# Missing analyses, multiclass_cancer_classification

Ranked. None may change a frozen model or preprocessing step. All are descriptive.

| Rank | Analysis | Why it matters here | Effort | Sketch |
| ---: | --- | --- | --- | --- |
| 1 | Simple baselines next to the six models | Without them a reader cannot judge 0.97 to 0.99 | Small | Majority class, one gene, nearest centroid, logistic on 10 genes. Select on training rows. See `checks/baselines.py` |
| 2 | Per-model intervals and error counts | One table shows that the models cannot be told apart | Small | Errors of 121 and Wilson interval per model and per class. See `checks/intervals.py` |
| 3 | Repeated stratified partitions | One split gives 1 to 3 errors per model | Medium | 30 splits, preprocessing refitted inside each, frozen hyperparameters, paired differences |
| 4 | Training seeds for MLP and autoencoder | The one-sample MLP advantage has no seed variability | Medium | 10 seeds, fixed thread count, report the range of errors |
| 5 | Harder stress test: fewer genes or fewer training samples | The only regime where methods can differ here | Medium | Already pending as learning curves. Label it exploratory |

Not worth doing:

- Larger hyperparameter grids. The validation set already saturates.
- DeLong or McNemar tests between models. With at most 3 errors none can be significant.
- Calibration refinement. 121 samples cannot resolve it.
- SHAP. It would explain a task that a few genes may solve, and invites biological reading.
- External validation is worth doing only with a cohort from other processing batches.
