# statistics-reviewer: scientific and statistical review (SCI)

Read `analysis_logic.md` (code-reviewer) and `profile.md` (data-auditor) first. Besides `findings.md`, write `missing_analyses.md`
(ranked; why it matters here, effort, short implementation sketch; include what is **not** worth doing).

Check:
- Is the unit of analysis the unit of replication?
- Does the model match the design (pairing, blocks, batch, repeated measures)? Are its assumptions met?
- **Null calibration:** permute labels, or use another negative control, and compare the number of "discoveries"
  with the observed one. Where n is too small to permute, say so.
- **Confounding:** is the headline explained by composition, quality or batch? Run the covariate sensitivity model,
  state collinearity, and test within a single group when possible.
- Robustness: leave-one-unit-out, reasonable alternative specifications, imputation.
- Multiplicity, post-hoc thresholds, selection on the outcome.
- Power or minimum detectable effect: "no hit" is not "no effect".
- Each claim in the README and report: supported, overstated or unsupported? Compare with the original study.
