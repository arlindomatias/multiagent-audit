# Statistical review: brca_tumor_normal_classification

**Headline conclusion: supported.** Tumor and tumor-adjacent normal breast samples of this cohort separate almost perfectly on expression, on held-out patients. Plate and source site alone cannot produce that result. Not supported: that any of the 12 models is better than another, or that the clustering adds independent evidence (COD-001). The result is also much easier than the report suggests: one gene with one threshold does as well as several of the models. No Critical finding.

[SCI-001] Agent: statistics-reviewer-brca | Severity: High | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared scripts/classification/report.py
Location: report Summary, "Performance" and Limitations; README "Classification"
Description: The report gives no baseline and never says the task is easy. A reader sees 12 models near 99 per cent and can credit the methods. A single gene with one threshold, both chosen on training data only, matches that level. So the comparison says little about the models, and the gene lists say little about which genes matter.
Evidence: checks/sci_baselines.R. Majority class: balanced accuracy 0.500. SPRY2, the best gene by training balanced accuracy: test sensitivity 0.970, specificity 1.000, balanced accuracy 0.985. That is above knn_k5, rf (0.982), lasso and elastic_net (0.984). By error count it is worse: 10 errors against 1 to 9. On test, 59 of 20,228 genes exceed 0.95 and 531 exceed 0.90, each with a training-set threshold (this count is descriptive). 16,626 genes differ at BH < 0.05, 4,247 also with |log2FC| > 1.
Recommendation: Add majority-class and single-gene rows to the performance table. State in the Summary that the contrast is strong enough for one gene to separate it.

[SCI-002] Agent: statistics-reviewer-brca | Severity: Medium | Confidence: High
Category: method
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R, report.py
Location: report Summary ("0 of 66 model pairs differ") and "Pairwise comparisons"
Description: "No pair differs" could not have come out otherwise by McNemar. It is lack of power, not evidence of equal models. The report does not say so, and still names a best model (COD-003). DeLong is also uninformative here, with AUC at the ceiling and 34 negatives.
Evidence: checks/sci_design.py. After Holm over 66 pairs, the first rejection needs p < 0.00076, so at least 12 discordant samples all in one direction. The largest number of discordant samples in any pair is 9 (dlda vs elastic_net).
Recommendation: State that the test set cannot distinguish these models. Do not name a winner.
Related: COD-003

[SCI-003] Agent: statistics-reviewer-brca | Severity: Medium | Confidence: High
Category: method
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R, report.py
Location: report Table of point estimates with bootstrap intervals; model_comparison figure
Description: Answer to the hand-off in VIS-002: a zero-error bootstrap interval is not acceptable as uncertainty. It affects more than specificity. PPV is 1 [1, 1] for the same eight models, and balanced accuracy and MCC inherit the collapse. The Wilson intervals exist in model_comparison.tsv but the report shows neither them nor their bounds. The bootstrap also cannot include split or training variability, from one split.
Evidence: 34/34 normals: Wilson [0.898, 1.000]. 33/34: [0.851, 0.995]. Holding sensitivity fixed, the specificity bound alone puts the balanced accuracy lower limit near 0.95 for knn_k1 and svm_linear, against the published 0.995. report.py prints "also have Wilson intervals in model_comparison.tsv" and its performance table omits those columns.
Recommendation: Show sensitivity and specificity with Wilson intervals in the report table. Say that bootstrap intervals collapse when no error occurs.
Related: VIS-002

[SCI-004] Agent: statistics-reviewer-brca | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared report.py
Location: report Limitations; config.yaml description
Description: Two limits of the design are missing. First, plate and tissue source site are confounded with class (DAT-002). Second, every "normal" is tissue next to a tumor from a breast cancer patient. The report never says "adjacent". The result does not transfer to healthy tissue and says nothing about diagnosis. The confounding does not explain the result, and the report can say that with evidence.
Evidence: checks/sci_design.py. Plate alone (call Normal if the plate had a training normal): balanced accuracy 0.760. Source site alone: 0.807. On the test samples from plates with both classes (158 tumor, 31 normal), the 12 saved models keep 0.978 to 0.997. 89 of 112 paired patients have a tumor on the same plate as the normal. No normal comes from a patient without a tumor. A case-insensitive search of the report text and READMEs finds no "adjacent". This check does not exclude other technical differences that follow tissue type.
Recommendation: Add two limitation lines: plate and site imbalance, with the mixed-plate result; normals are tumor-adjacent, so no diagnostic or screening meaning.
Related: DAT-002

[SCI-005] Agent: statistics-reviewer-brca | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: brca_tumor_normal_classification; shared 07_enrichment.R, report.py
Location: scripts/classification/07_enrichment.R:17-22; report "Reactome enrichment"
Description: Up and down genes are tested together and the report gives no direction and no tissue-composition caveat. All cell-cycle signal comes from the 35 up genes. The 65 down genes, the majority, enrich nothing in Reactome, so the list does not describe them. Bulk tumor and adjacent tissue differ in cell mix, above all fat. The cell-cycle result fits higher proliferating-cell share and activity in bulk tumor. It is not a mechanism, and the lists and model weights are not markers of cancer cells.
Evidence: checks/sci_enrichment.R: up genes alone, 56 pathways; down genes alone, 0. checks/sci_baselines.R: a five-gene adipose score (ADIPOQ, FABP4, PLIN1, LPL, CIDEC) is higher in normals (AUC 0.95) and with one threshold reaches balanced accuracy 0.926 on test. A proliferation score reaches AUC 0.97. Marker scores are a proxy, not a purity estimate.
Recommendation: Report up and down separately and add one sentence on composition.
Related: COD-007, VIS-009

[SCI-006] Agent: statistics-reviewer-brca | Severity: Low | Confidence: High
Category: method
Projects affected: brca_tumor_normal_classification; shared 05_compare_models.R
Location: scripts/classification/05_compare_models.R, pairwise block
Description: McNemar and DeLong treat samples as independent, while 35 test patients give two samples each. It changes no conclusion, since no pair could reach significance (SCI-002).
Recommendation: Note it in the section text.

## Checks that found no problem
- Unit of analysis for intervals: the bootstrap resamples patients, paired across models.
- Confounding by plate or site as the sole explanation: rejected, see SCI-004.
- Selection on test: models have no test-tuned setting; only the "best" label uses test (COD-003). Class imbalance is handled with suitable metrics; PR AUC for Normal states its chance level in the report text.
- Claims: no sentence in the report or README found by search for "biomarker", "diagnos", "clinic" or "prognos". No causal claim seen.
- Copy number: solid-tissue normals (code 11, median 0.00005) are as flat as blood (0.00004), so pooling normals does not change the contrast with tumors (0.25). No test is claimed.
- Null calibration by label permutation: not run. Separation this large leaves no doubt that it exceeds chance.
- Metastatic samples: 7 of 1,100 tumors, too few to move any metric materially.

## Not checked
- Variability over splits and seeds for the 12 models: needs retraining, not allowed.
- External validation: no second cohort, no downloads.
- Purity or cell-fraction adjustment: no purity table in the project.
- Correlation-aware gene-set test (camera, fry) on a full ranking.
- Plate-restricted retraining, which would test whether models use plate at all.

## Hand-offs
- orchestrator: SCI-001 is the finding that changes how the headline reads; re-run checks/sci_baselines.R in Phase 3.
