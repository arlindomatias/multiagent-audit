The headline conclusion is supported. All six models classify the 121 test tumours with 1 to 3 errors, and the MLP's advantage over logistic regression is not established. The report says this, calls the task easy and makes no screening or diagnostic claim. What it does not show is how little this design could ever have found. No published conclusion is invalidated. There is no Critical or High finding.

[SCI-201] Agent: statistics-reviewer-multiclass | Severity: Medium | Confidence: High
Category: method
Projects affected: multiclass_cancer_classification
Location: scripts/expression_classification/report.py:240-242 ("The task is easy"); report.html, "All six models side by side"; results/model_comparison.tsv
Description: No baseline is reported. A reader cannot tell what six models at 0.97 to 0.99 add. "The task is easy" is asserted and never measured. A nearest centroid on all 20,531 raw features, with no selection, scaling or tuning, makes the same number of test errors as logistic regression, SVM and PCA. It makes fewer than the forest and the autoencoder. Logistic regression on the 10 highest-variance genes reaches 0.950. A single gene is not enough (0.585), so the task is not a one-rule problem.
Evidence: `checks/baselines.py`, selection and fitting on the 560 training rows. Test macro F1 and errors of 121:

| Baseline | Macro F1 | Errors |
| --- | ---: | ---: |
| Majority class | 0.108 | 76 |
| One gene, 4 thresholds | 0.585 | 33 |
| Logistic, 10 random genes (one draw) | 0.773 | 24 |
| Logistic, 5 genes by F statistic | 0.651 | 30 |
| Logistic, 10 genes by F statistic | 0.920 | 8 |
| Logistic, 10 highest-variance genes | 0.950 | 6 |
| Nearest centroid, all raw features | 0.986 | 2 |

Over 30 stratified 560/121 resplits, mean macro F1 is 0.995 for the raw centroid and 0.982 for the 10 highest-variance genes.
Recommendation: Add majority, nearest centroid and a 10-gene logistic regression to the report, labelled as descriptive and added after test release.
Related: SCI-202

[SCI-202] Agent: statistics-reviewer-multiclass | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: multiclass_cancer_classification
Location: report.py:96-108; reports/initial_comparison.md:11-14 and "Findings"; results/primary_contrast.tsv
Description: The primary comparison could not have succeeded on this test set. Logistic regression makes 2 errors, so even a perfect model differs from it on 2 samples. The exact McNemar p value is then 0.5 at best. The bootstrap lower bound would also stay at 0. "The lower bound touches zero" reads as a near miss. It is what any such small advantage must give. The released advantage is one KIRC sample, from one MLP training seed.
Evidence: `checks/intervals.py`. A resample holds neither logistic error with probability (21/22)^22 x (20/21)^21 = 0.129, above the 0.025 tail. For the released single discordant sample it is 0.359. In 30 resplits (`checks/baselines.py`) the same logistic setting averages 0.23 errors and macro F1 0.998. The frozen split (2 errors, 0.986) sits near the bottom of that range (0.986 to 1.000). On a typical split there is no headroom at all. Resplit test sets overlap, so these are not independent estimates.
Recommendation: State that with 121 samples and 2 baseline errors the design cannot show an MLP advantage. The answer to the project question is "cannot be determined here", not "slightly better".
Related: SCI-201, SCI-203

[SCI-203] Agent: statistics-reviewer-multiclass | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: multiclass_cancer_classification
Location: report.py:171-178 and the per-class table; reports/extension_comparison.md "Findings"; reports/reduction_comparison.md:12-13; results/per_class_metrics.tsv
Description: Point values are published without intervals or error counts per model. The documents say the forest "scored below both initial models" and the autoencoder "below the PCA pipeline". The report says the MLP "leads". All these differences are 1 or 2 samples. No pair of the six models can be told apart. Perfect COAD scores on 12 samples are compatible with recall 0.76. The caveats present ("ranking carries little weight", "exploratory") are correct but give no magnitude.
Evidence: `checks/intervals.py`. Errors: MLP 1; logistic, SVM, PCA 2; forest, autoencoder 3. Smallest possible McNemar p over all pairs is 0.5. Stratified bootstrap of macro F1 (4,000 replicates) and Wilson accuracy:

| Model | Macro F1 [95%] | Accuracy [95%] |
| --- | --- | --- |
| MLP | 0.993 [0.978, 1.000] | 0.992 [0.955, 0.999] |
| Logistic, SVM, PCA | 0.986 [0.965, 1.000] | 0.983 [0.942, 0.995] |
| Forest | 0.979 [0.950, 1.000] | 0.975 [0.930, 0.992] |
| Autoencoder | 0.973 [0.936, 1.000] | 0.975 [0.930, 0.992] |

Wilson intervals per class: COAD 12/12 gives [0.758, 1.000]; COAD 11/12 gives [0.646, 0.985]; LUAD 19/21 recall gives [0.711, 0.973]; BRCA 45/45 gives [0.921, 1.000]. Bootstrap intervals collapse to zero width for error-free classes, so use Wilson per class.
Recommendation: Add error counts and Wilson intervals to the comparison tables. Replace "scored below" and "leads" with "differs by one or two samples".
Related: SCI-202, VIS-204

[SCI-204] Agent: statistics-reviewer-multiclass | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: multiclass_cancer_classification
Location: reports/reduction_comparison.md:13 and table; report.html exploratory, all-models and per-class tables; note only at report.py:250-256
Description: The autoencoder value 0.9728 is quoted as a result without its instability. reduction_comparison.md never mentions it, yet states that the autoencoder scored below PCA. In one of three recorded runs it gave 0.9861, equal to PCA. That statement is therefore not stable. The report carries the note only under "Limits", after the tables. The README does report it.
Evidence: `grep -n "determin" reports/reduction_comparison.md` returns nothing. README.md:98-99. COD-203 gives a partial cause.
Recommendation: Add a dated note to reduction_comparison.md. Mark the autoencoder row in each report table as one run of a variable fit.
Related: COD-203, VIS-204, REP-001

[SCI-205] Agent: statistics-reviewer-multiclass | Severity: Low | Confidence: High
Category: method
Projects affected: multiclass_cancer_classification
Location: results/validation_candidates.tsv; README.md:91; reports/*_training.md
Description: 24 of 27 candidates score 1.000, so grid order chose every hyperparameter of all six pipelines. They are defaults, not selections. The only candidates rejected, the RBF SVMs (0.980 to 0.991), lost by one or two validation samples. That is no evidence for a linear kernel. The report states this under "Limits". The README says "Selection used validation macro F1 only" without the caveat. The MLP stopping epoch is different: it used validation loss, which still varied.
Evidence: results/validation_candidates.tsv.
Recommendation: Add one README sentence: validation saturated and tie rules decided.

[SCI-206] Agent: statistics-reviewer-multiclass | Severity: Low | Confidence: Medium
Category: interpretation
Projects affected: multiclass_cancer_classification
Location: report.py:243-245
Description: The limitation names dependence between samples, not confounding. Tumour type may coincide with processing batch or collection site. A model could then use technical signal, and a random split cannot reveal it. No covariates exist to test this. That the five types were processed separately is background knowledge about the source cohort, not verified from the repository.
Evidence: data-auditor/profile.md: no patient, batch or site fields.
Recommendation: Add "batch or site may be confounded with tumour type and cannot be tested".
Related: DAT-002

## Checks that found no problem

- Screening and diagnosis: report.py and the comparison records deny both. No document contradicts the objective.
- Biology and causality: the loadings and variance captions deny biological meaning. No SHAP, no biomarker claim.
- Contrast method: paired, class-stratified, on identical test IDs, described as conditional on fixed models and not as equivalence. A paired method was the right one.
- "The lower bound touches zero, so the advantage is not established" matches results/primary_contrast.tsv.
- Saturated validation and tie-breaking are disclosed in report.html and the training records.
- Exploratory status of SVM, forest, PCA and autoencoder is stated wherever their documents report results.
- Frozen logistic setting refitted independently on 1,000 variance features reproduces test macro F1 0.9861 with 2 errors.

## Not checked

- MLP and autoencoder seed variability, and resplit stability of the released models other than logistic regression. No project model was retrained.
- Label permutation was not run. Majority class and random genes served as negative controls.
- Batch or site confounding: no covariates.
- External validity: no second cohort.
- `baselines.py` output comes from one complete run of 30 resplits. Only its header comment was edited afterwards, and it was not rerun. `intervals.py` was rerun.

## Hand-offs

- orchestrator: SCI-201 to SCI-204 can be fixed by report text and descriptive tables. None needs a model or preprocessing change. Adding baselines after test release must be labelled so.
- figure-reviewer-multiclass: none. VIS-204 already covers the figure side of SCI-203 and SCI-204.
