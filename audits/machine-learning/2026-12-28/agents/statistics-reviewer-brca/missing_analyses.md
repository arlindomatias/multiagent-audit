# Missing analyses, ranked

1. Baseline rows (majority class, best single training gene). Why: frames every number (SCI-001). Effort: small. Sketch: a `stump` model in models/, gene and threshold from training rows.
2. Wilson intervals in the report table. Why: the only honest specificity uncertainty here (SCI-003). Effort: trivial; columns already exist.
3. Performance on plates with both classes. Why: answers the confounding question (SCI-004). Effort: small; a filter on saved predictions.
4. Up and down enrichment separately. Why: SCI-005. Effort: small.
5. Repeated patient-grouped splits, with spread per model. Why: one split only. Effort: medium; a loop over seeds. Expect ties to remain.

Not worth doing: more models, hyperparameter tuning, finer pairwise tests, label permutation. The task is at the ceiling. External validation is only worth it if a claim of transfer is ever made.
