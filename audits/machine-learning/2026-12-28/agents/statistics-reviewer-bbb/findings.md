# statistics-reviewer-bbb findings

Reviewed by the orchestrator, not by a delegated agent. Every attempt to delegate a BBB task
was refused by the model safety classifier with `[bio]`, a false positive on the subject
matter.

Audited commit `ef955bde1d904796ea959c0ef4ae4d703c019a9d`.

Built on `agents/code-reviewer-bbb/findings.md`, `agents/figure-reviewer-bbb/findings.md` and
the BBB section of `agents/data-auditor/findings.md`, all written by the orchestrator for the
same reason.

## Is the headline conclusion supported?

Yes, as stated. The project claims that an RBF SVM on chiral Morgan fingerprints reaches
out-of-fold Brier 0.1092 and ROC-AUC 0.829 on 1,832 development structures, that it is not
distinguishable from Extra Trees / FS04, that specificity is low for every procedure, and that
the 459-structure holdout has never been opened. Every one of those statements is true of the
tables, and the hedges are in the README and the report, not buried. The project does not claim
a biomarker, a mechanism, a clinical use or an external validation; it says in its second
sentence that the probability refers to the benchmark label and not to human brain exposure.
No finding below changes a published number or reverses a published conclusion.

What is missing is a reference point that would let a reader judge how much the modelling
bought. That is SCI-101, the only Medium finding.

[SCI-101] Agent: statistics-reviewer-bbb | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: BBB_permeability
Location: README.md results table; scripts/reporting/bbb_report.py:125-170; results/baseline_metrics.tsv
Description: The weakest reference the project reports is training-fold class prevalence,
ROC-AUC 0.499. Everything is measured against that floor or against FS07 logistic regression,
which is already a 12-descriptor plus 2,048-bit model. No baseline in between is reported, so
a reader cannot tell how much of the discrimination needs a model at all. One unfitted
descriptor gets most of the way: **topological polar surface area alone, used raw as a score
with no fitting, reaches ROC-AUC 0.7891 on the same 1,832 development structures, against
0.8287 for the selected SVM / FS05 and 0.8476 for the best candidate in the whole 16-model
grid.** Four representations, six algorithms, a nested hyperparameter search and grouped
calibration therefore buy about 0.04 to 0.06 AUC over a single number that needs no training
data. That is a real gain and worth reporting, but the report's framing makes it look larger
than it is.
Evidence: `checks/single_descriptor_baseline.py`, run from `BBB_permeability`. All twelve FS01
descriptors, best sign per descriptor:

| Descriptor | AUC |
|---|---:|
| TPSA | 0.7891 |
| NumHDonors | 0.7412 |
| NumHAcceptors | 0.7336 |
| MolWt | 0.6664 |
| HeavyAtomCount | 0.6520 |
| MolLogP | 0.6363 |

Two caveats that favour TPSA and that the number above does not correct for: it is computed on
all 1,832 rows rather than out of fold, and the sign and the choice of best descriptor use the
labels. Nothing is fitted, so the optimism is small, but the honest reading of the gap is "at
least 0.04 AUC", not "exactly 0.04".
Recommendation: Add the best single descriptor as a third row to the baseline table, beside
training-fold prevalence and FS07 logistic regression. It costs one line of code and it is the
reference a reader of this literature will expect.

[SCI-102] Agent: statistics-reviewer-bbb | Severity: Low | Confidence: High
Category: interpretation
Projects affected: BBB_permeability
Location: README.md results table; results/nested_comparison.tsv
Description: The selected model is fourth of sixteen on discrimination. SVM / FS05 has
ROC-AUC 0.8287; Extra Trees / FS04 has 0.8476, Random Forest / FS04 0.8431 and SVM / FS07
0.8332. Selection was by Brier loss, where SVM / FS05 is first by 0.0002 over Extra Trees /
FS04. Brier mixes discrimination and calibration, so the two orderings can disagree and here
they do: the choice is a calibration result, not a discrimination result. The README table
prints both columns side by side, so the numbers are there, but no sentence says that the
criterion decided the winner, and the AUC column quietly contradicts the bold row.
Evidence: `results/nested_comparison.tsv`, columns `brier_score` and `roc_auc`, sorted by
`delta_brier`; the first four rows are svm/FS05 0.1092 / 0.8287, extra/FS04 0.1094 / 0.8476,
rf/FS07 0.1105 / 0.8304, rf/FS04 0.1108 / 0.8431.
Recommendation: One sentence next to the table: the ranking is by Brier loss, and on
discrimination alone Extra Trees / FS04 leads.

[SCI-103] Agent: statistics-reviewer-bbb | Severity: Low | Confidence: High
Category: method
Projects affected: BBB_permeability
Location: scripts/reporting/bbb_report.py:158-160; results/nested_comparison.tsv
Description: The report prints "{n_below_zero} paired intervals stayed below zero" for sixteen
simultaneous comparisons against one reference. The count is 5. With no multiplicity
adjustment, roughly one of sixteen 95 per cent intervals is expected to exclude zero by chance,
so five is more than chance but the weakest of them is not safe: Random Forest / FS04 has an
upper bound of -0.00097, which any adjustment would push across zero. The figure footer and
the shortlist paragraph both say there is no multiplicity adjustment, so this is disclosed; it
is the sentence that states the count of 5 that carries no qualifier.
Evidence: `results/nested_comparison.tsv`, `ci_upper` values below zero: svm/FS05 -0.004437,
extra/FS04 -0.001741, rf/FS07 -0.002850, svm/FS07 -0.002858, rf/FS04 -0.000971.
Recommendation: Put the qualifier in the same sentence as the count, or report how many
survive a Holm adjustment.

## Checks that found no problem

- **Every number in the README results table matches the tables.** SVM/FS05 0.1092 / 0.829 /
  97.9 % / 33.1 %, Extra Trees/FS04 0.1094 / 0.848 / 98.2 % / 29.8 %, Random Forest/FS04
  0.1108 / 0.843 / 97.0 % / 34.3 %, Logistic/FS07 0.1213 / 0.829 / 94.7 % / 41.2 %,
  prevalence 0.1576 / 0.499 / 100 % / 0 %, all from `results/nested_comparison.tsv` and
  `results/baseline_metrics.tsv`. The stated 240 false positives and 31 false negatives follow
  from sensitivity 0.9790 on 1,473 positives and specificity 0.3315 on 359 negatives.
- **The selection is not overstated.** The README says in its own words that SVM and Extra
  Trees are not distinguishable and gives the interval, -0.0002 with 95 per cent limits
  -0.0067 to +0.0064, which matches `results/model_contrasts.tsv` exactly. The report adds
  "This interval establishes neither superiority nor equivalence". Both are correct.
- **Low specificity is stated, not hidden.** The README says "Specificity is low for every
  procedure" and prints the number. The baseline figure draws the prevalence line and the
  `prior` row with 0 of 359 true negatives. For the record, at threshold 0.5 the selected model
  moves positive predictive value from the 80.4 per cent base rate to 85.7 per cent, and
  negative predictive value from 19.6 per cent to 79.3 per cent. The model is clearly
  informative; it simply recovers only a third of the negatives at that threshold. Neither the
  README nor the report claims otherwise.
- **The uncertainty is correctly described as incomplete.** The intervals condition on fixed
  predictions and omit refitting and selection uncertainty, and the README and the report both
  say so. That is the right caveat and it is rare to see it stated.
- **No unbiased estimate is claimed, because none exists.** The 459-structure holdout has never
  been scored by any rule, which `code-reviewer-bbb` verified in the code. Every published
  number is development cross-validation and every figure says so on its face. The project
  does not present a development estimate as a test estimate anywhere.
- **The class-weighting trade-off is quantified, not asserted.** Balanced logistic FS01 reaches
  specificity 0.666 against 0.265 unweighted, at sensitivity 0.752 against 0.971. The report's
  sentence "Class weighting improved specificity at the cost of sensitivity" is exactly what
  the table shows.
- **Differential retention is disclosed.** The project measured that PubChem linkage keeps
  BBB- at 34 to 48 per cent against BBB+ at 51 to 61 per cent, lifting positive prevalence from
  73.0 to 80.4 per cent, and says "class weighting cannot recover the missing chemistry". See
  the BBB profile in `agents/data-auditor/findings.md`. This is the project's largest threat to
  validity and the project found it itself.
- **No overclaiming.** README line 4 reads "The probability refers to the benchmark label, not
  to human brain exposure" and line 5 "This is research in progress, not a clinical tool". The
  interpretation section ends "These rankings do not establish causal features or transport
  mechanisms". The transfer cohort is explicitly refused as external validation because of
  shared connectivity and citations.
- **The holdout is not described as external.** It shares 49 of 50 reference tokens with
  development (COD-104), and the report states the shared-token count rather than calling the
  partition independent.

## Not checked

- No formal test of SVM / FS05 against the TPSA baseline. The 0.04 AUC gap is reported as a
  descriptive comparison, not as a hypothesis test, and the two estimates are not computed on
  the same footing (out-of-fold against in-sample).
- The bootstrap procedure behind the paired intervals was not re-implemented or re-run. Whether
  5,000 component resamples within folds is the right resampling unit for this design was
  judged by reading `scripts/modeling/paired_brier.py`, not by simulation.
- The calibration metrics (ECE, slope, intercept) in `results/calibration.tsv` were not
  recomputed from the prediction files.
- The expansion, abstention, asymmetric-threshold and regression-audit sections of the report
  were not reviewed. They sit behind rules that `code-reviewer-bbb` also left unread.
- The B3DB label itself was taken as given. Whether a published BBB+/BBB- dichotomy derived
  from heterogeneous logBB measurements is a coherent target is a question about the source,
  not about this project, and the README already says the probability refers to the benchmark
  label.

## Hand-offs

- Orchestrator: SCI-101 is the one finding here worth acting on. It is an addition to the
  report, not a correction, and it changes no result. The other two are one sentence each.
- `reproducibility-checker`: BBB was outside your scope and nothing in this project has been
  checked for regeneration. If that scope is ever reopened, start with whether `plots/*.png`
  and `results/*.tsv` rebuild from the current code, since every finding above rests on those
  tables being what the code produces.
