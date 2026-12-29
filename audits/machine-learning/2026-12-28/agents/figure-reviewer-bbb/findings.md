# figure-reviewer-bbb findings

Reviewed by the orchestrator, not by a delegated agent. Every attempt to delegate a BBB task
was refused by the model safety classifier with `[bio]`, a false positive on the subject
matter. All six published figures were opened and looked at, not only read as code.

Audited commit `ef955bde1d904796ea959c0ef4ae4d703c019a9d`.

These figures are the strongest of the three projects. Three Low findings, nothing above.
Six of the seven PNGs were opened; `baseline_random.png` was not.

[VIS-101] Agent: figure-reviewer-bbb | Severity: Low | Confidence: High
Category: visual
Projects affected: BBB_permeability
Location: plots/applicability.png, both panels; scripts/reporting/bbb_report.py:254
Description: The two panels sit side by side on a shared y axis, captioned "Development Brier
loss versus coverage under separate filters", which invites the reader to compare them. They
are not comparable evidence. The left panel filters by Tanimoto similarity to the nearest
training structure, an input-space criterion that is independent of the model's output. The
right panel filters by the model's own predicted confidence, so a falling Brier loss at lower
coverage is partly arithmetic: discarding the rows where the model is unsure necessarily
lowers its mean squared probability error. The right curve would slope down for a model with
no skill at all. Nothing on the figure or in the caption says this.
Evidence: plots/applicability.png, right panel, "Minimum predicted confidence", all four
procedures fall from about 0.11 at 100 per cent coverage to 0.00 to 0.02 at the left end. The
surrounding report text at bbb_report.py:236-250 does say "The settings reuse one development
cohort. Changes in retained populations affect comparisons", which is a general caution, not
this specific one.
Recommendation: Say in the caption that the confidence filter conditions on the model's own
output, so its curve is not an independent measure of accuracy.

[VIS-102] Agent: figure-reviewer-bbb | Severity: Low | Confidence: High
Category: visual
Projects affected: BBB_permeability
Location: plots/reliability.png, subtitle and all 24 panels
Description: Circle area encodes bin size, which is the right way to show bin support, but
there is no size legend and no bin count anywhere on the figure. A reader can see that one
bin is larger than another and cannot tell whether a small circle rests on 3 structures or on
60. The leftmost points, which carry the whole visual impression of over-confidence for the
balanced logistic panels, are exactly the ones whose support is unknown.
Evidence: plots/reliability.png, subtitle reads "Scaffold CV / Development only • Circle area
reflects bin size • Dashed line: perfect calibration"; no scale, legend or annotation gives a
count. `results/reliability_bins.tsv` holds the counts, so the data exists.
Recommendation: Add a three-point size legend, or annotate the smallest and largest bin counts.

[VIS-103] Agent: figure-reviewer-bbb | Severity: Low | Confidence: High
Category: visual
Projects affected: BBB_permeability
Location: plots/importance_ranks.png, row labels; plots/morgan_collisions.png, row labels
Description: Both interpretation figures identify features by index alone: MACCS keys 146,
139, 140, 131, 8, 95, 75, 54, 25, 97, 92, 65, and Morgan bits 0807, 0650, 1152 and so on.
Neither figure, and neither caption, says what any of them is. The project does hold the
mapping, in `results/maccs_dictionary.tsv` and `results/morgan_environments.tsv`, so the
reader can resolve them by hand from elsewhere in the report.
Evidence: plots/importance_ranks.png left panel row labels are bare integers; the footer names
only the attribution method per column. plots/morgan_collisions.png labels rows `Morgan_0807`
and so on.
Recommendation: Put the MACCS key description on the left panel row labels, where the strings
are short enough to fit.

## Checks that found no problem

- **Numbers match the tables.** Every confusion count in `baseline_scaffold.png` matches
  `results/baseline_metrics.tsv` exactly: prior 0/359/0/1473 for all four representations,
  logistic FS01 95/264/42/1431, logistic FS07 148/211/78/1395, balanced FS01 239/120/365/1108,
  balanced FS05 173/186/132/1341. `morgan_collisions.png` shows twelve bits, every one with 4
  to 11 distinct sparse identifiers, which is exactly the report's sentence "All twelve leading
  logistic bits had this ambiguity".
- **Prevalence is never hidden.** `baseline_scaffold.png` includes the `prior` row, whose ROC
  is the diagonal and whose confusion counts are 0 true negatives out of 359. The
  precision-recall panels draw the 0.80 prevalence line as a dashed reference. A reader can
  see at a glance that 80 per cent positive prevalence is the baseline to beat, and that the
  unweighted models recover only 95 to 148 of 359 negatives.
- **Chance and reference lines** are drawn on every panel that needs one: the ROC diagonal,
  the precision-recall prevalence line, the calibration identity, and the vertical reference
  dashes in `nested_comparison.png`.
- **Scope is stated on the figure itself**, not only in the text. `baseline_scaffold.png`
  reads "Development only / Scaffold grouped CV / 1,832 out-of-fold predictions per model";
  `nested_comparison.png` reads "Cross-validated development predictions only • 1,832
  structures • Reference: logistic_FS07"; `reliability.png` reads "Scaffold CV / Development
  only". No figure can be mistaken for held-out performance.
- **Multiplicity is disclosed on the figure.** `nested_comparison.png` carries the footer
  "Dashed lines: reference. Paired intervals condition on fixed predictions; no adjustment for
  multiple comparisons." Sixteen candidates are compared against one reference in that panel,
  and the figure says so.
- **Axis direction is labelled** in `nested_comparison.png`: "← Lower loss than reference" and
  "Higher loss →". The Brier axis is centred on zero and symmetric.
- **No truncated bar axis.** `morgan_collisions.png` starts all three panels at zero and prints
  the value beside every bar.
- **Interpretation figures do not overclaim.** `importance_ranks.png` shows ranks, not
  magnitudes, and shows the disagreement openly: Morgan bit 1152 is rank 3 for logistic
  regression and rank 2043 for the SVM. `morgan_collisions.png` exists specifically to show
  that each "important" bit folds 4 to 11 distinct substructures together. The report text
  closes with "These rankings do not establish causal features or transport mechanisms".
- **No unused or unproduced figure.** `plots/` holds exactly seven PNGs and the report makes
  exactly seven `figure(...)` calls, one per file: `baseline_scaffold`, `baseline_random`,
  `nested_comparison`, `reliability`, `applicability`, `morgan_collisions`, `importance_ranks`,
  at bbb_report.py:150, 151, 170, 210, 254, 273, 274.

## Not checked

- `plots/baseline_random.png` was not opened. It is the grouped-random twin of
  `baseline_scaffold.png`, drawn by the same code path.
- The figures were not regenerated, so it is not confirmed that the PNGs on disk are what the
  current code produces. `reproducibility-checker` was scoped away from this project.
- `reports/report.html` was not rendered or read as a whole, only the generator that writes it.
  Figure placement, size on the page and legibility in the published layout are unverified.
- The published page was not fetched.
- Colour-blind safety of the four-colour series in `applicability.png` was judged by eye only.

## Hand-offs

- `statistics-reviewer-bbb`: three facts the figures make visible and that your reading should
  rest on. First, prevalence is 80.4 per cent positive, and the `prior` baseline scores Brier
  0.1576 while the best procedure scores 0.1213, so the whole improvement over "always
  positive" is 0.036 Brier. Second, specificity at threshold 0.5 is between 26 and 41 per cent
  for every unweighted procedure and between 48 and 67 per cent for the class-weighted ones,
  at a cost in sensitivity; in `nested_comparison.png` every one of the 16 nested candidates
  sits between about 25 and 37 per cent specificity against 95 to 100 per cent sensitivity.
  Third, the 16 nested Brier differences all lie within ±0.025 of the reference and most
  intervals cross zero. Ask whether the report's selection of SVM / FS05 is presented as more
  settled than those intervals allow; the text at bbb_report.py:176-183 appears to say the
  opposite ("This interval establishes neither superiority nor equivalence"), which is to its
  credit.
- `reproducibility-checker`: nobody has verified that `plots/*.png` regenerate from the current
  code. If the BBB scope is ever reopened, this is the gap.
