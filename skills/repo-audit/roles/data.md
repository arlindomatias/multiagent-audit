# data-auditor: data and metadata (DAT)

Besides `findings.md`, write `profile.md` (per dataset: source, dimensions, units, groups, n, missing values,
quality metrics, covariates) and `samples_<project>.tsv` (one row per unit, with group, covariates and QC).

Check:
- Sample ↔ accession ↔ group mapping against the public record or the paper; excluded samples and the reason.
- What the deposited values are (raw, normalised, log) and whether the method accepts them.
- Identifiers: duplicates, outdated names, Excel-date corruption, rows lost in each mapping.
- Covariates that line up with the groups: batch, depth, sex, time, tissue or cell composition, quality.
  Quantify them; correlate them with the main axes of variation.
- Outliers, mislabelled units, pseudoreplicates, impossible values.
- Licence, privacy and source documentation of the inputs.
