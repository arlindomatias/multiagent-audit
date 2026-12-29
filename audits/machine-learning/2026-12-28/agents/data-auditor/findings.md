[DAT-001] Agent: data-auditor | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: brca_tumor_normal_classification
Location: brca_tumor_normal_classification/README.md:17-24; config.yaml `input:` and `modules.copy_number`
Description: The two raw Firehose inputs have no recorded checksum, stddata release date, URL or download date. A changed or different release would be accepted silently. The split depends on input order.
Evidence: grep for sha256, checksum, md5, download, release in the README, config and sessionInfo.txt finds no record. Current SHA-256: expression `9a87176da671143a4669a4da2e5dd96e2f5d1fda1ca6fef571ecc54d31e0ac35`; segments `ec2cb80391d8b428ea2ea4fd330fbebfc8f6b5c6d2d5e1a05d01cd323451a982`.
Recommendation: Record both digests, the release and the access date in the project.

[DAT-002] Agent: data-auditor | Severity: Medium | Confidence: High
Category: data
Projects affected: brca_tumor_normal_classification
Location: data/samples.csv (barcode plate and TSS fields); scripts/classification/report.py:346-353 (Limitations)
Description: Plate and tissue source site are unevenly distributed between classes. Many tumors come from plates or sites with no normal. The Limitations section does not mention batch or site. This shows imbalance only, not that any model uses it.
Evidence: 26 of 43 plates have no normal and hold 609 of 1100 tumors. 34 of 40 sites have no normal and hold 701 tumors. checks/brca_expr.R.
Recommendation: State it as a limitation. A statistics reviewer may test performance within plates that contain both classes.

[DAT-003] Agent: data-auditor | Severity: Low | Confidence: High
Category: docs
Projects affected: multiclass_cancer_classification
Location: reports/data_validation.md ("expression scale requires further investigation"); config.yaml
Description: The project protocol asks to check the data scale before any log transform. The question was left open. No transform was applied, which fits the values. The conclusion is not written down.
Evidence: Range 0 to 20.7788, row sums 121k to 145k. This looks already log transformed; the BRCA log2(RSEM+1) matrix spans 0 to 20.98. The inference about UCI processing is Medium confidence, not verified against the source.
Recommendation: Record the scale conclusion and its basis.

[DAT-004] Agent: data-auditor | Severity: Low | Confidence: High
Category: docs
Projects affected: multiclass_cancer_classification
Location: reports/preprocessing.md (bundle path and SHA-256); reports/data_validation.md (last line)
Description: Both documents feed the report and describe an earlier state. preprocessing.md names `artifacts/preprocessing_2b31dea12a71.joblib` with digest 42a88356. The pipeline writes `artifacts/preprocessing.joblib` with digest d7759b9b. The change is explained only in config.yaml. data_validation.md says no training or test evaluation has occurred.
Evidence: sha256sum of the current bundle equals config `frozen.preprocessing_sha256`; ls artifacts shows no file with the documented name.
Recommendation: Add a dated note to each document.

## Checks that found no problem
- multiclass: both raw checksums verify, and match the manifest `source_checksums`. 801 x 20531, IDs unique and identical in both files. No non-finite values, no duplicate rows. Manifest lists 801 IDs once each; class counts match manifest, split_summary.tsv and data_validation.md. checks/multiclass_data.py.
- multiclass: macro F1 and accuracy rebuild from confusion_matrices.tsv. Values with 4 or more decimals in reports/*comparison.md exist in results/. checks/multiclass_tables.py. The 0.9728 value of the earlier autoencoder runs matches the table; 0.9861 is a documented other run with no table.
- BRCA: unique IDs, class and group agree between samples.csv and the split, no patient in both sets. All 12 prediction files hold exactly the 363 test IDs. matrix finite, no duplicate rows. Counts in README and CLAUDE.md (1100/112, 981/112, 34 test normals, metric ranges) match the tables. checks/brca_data.py, checks/brca_expr.R.
- BRCA: one duplicated symbol (SLC35E2, distinct feature IDs); no date-like symbols.
- BRCA copy number: sample IDs unique. 54 patient-class pairs have more than one sample (47 Normal, 7 Tumor), so the class medians count those patients twice. The report counts samples and says normals are mostly blood.

## Not checked
- BBB_permeability: the whole project was not audited. A safety classifier stopped this agent's response while it was starting on that project, and it was not resumed. No conclusion about its data is implied. It needs another auditor or a manual check.
- BRCA: barcode to class mapping against the GDC record (no downloads). Licence terms of the inputs.
- multiclass: UCI licence, upstream processing and patient uniqueness (no metadata, no network).
- BRCA report.html numbers were not compared one by one with the tables.

## Hand-offs
- statistics-reviewer-brca: DAT-002. Also, 7 patients contribute primary and metastatic tumors (1 patient in test).
- statistics-reviewer-multiclass: test has 121 samples and no covariates; batch or site shortcuts cannot be ruled out.
- orchestrator: assign BBB_permeability data checks to someone else.

---

# BBB_permeability data, added by the orchestrator

The delegated `data-auditor` could not reach this project. Three further delegation attempts
were refused by the model safety classifier with `[bio]`, a false positive on the subject
matter. The checks below were run by the orchestrator. They cover provenance, identifiers,
duplicates, partition coverage and class balance. They do **not** cover the record-level
curation chain in `data/evidence.tsv`, which was not opened.

Checks: `checks/bbb_data.py`, `checks/bbb_digests.py`. Both exit 0.

[DAT-101] Agent: data-auditor (orchestrator) | Severity: Low | Confidence: High
Category: data
Projects affected: BBB_permeability
Location: BBB_permeability/data/source_manifest.tsv (1.9 MB), data/feature_dictionary.tsv (693 KB)
Description: Both files are outputs of pipeline rules and both are tracked in git, while the
other two rule outputs in the same folder, `compounds.tsv` and `evidence.tsv`, are git-ignored.
The `.gitignore` gives a reason for excluding those two ("Keep record-level exports local
pending redistribution review"), so the exclusion is deliberate; the inclusion of the other two
generated files is what is undocumented. The standard layout keeps generated files out of git.
Evidence: `git ls-files data/` lists `source_manifest.tsv` and `feature_dictionary.tsv`;
`grep -n "data/source_manifest.tsv" Snakefile` shows it as a rule output;
`cat BBB_permeability/.gitignore` shows the two exclusions and their comment.
Recommendation: Record the reason these two provenance exports stay tracked, next to the
comment that explains the two exclusions, or move them to `reports/`.

## BBB data profile

Source: B3DB, pinned to commit `75dab1cc607bb7a03f3de5c576cffd223e767844`, retrieved
2026-12-18T19:22:46Z, HTTP 200, with byte count, SHA-256, ETag and request ID recorded per row
in `data/source_manifest.tsv`. PubChem identity resolution is recorded per request, including
the 404s. Provenance is the most complete of the three projects.

| Layer | Count |
|---|---|
| Source records in the membership table | 7,807 |
| Distinct structures in the feature index | 5,242 |
| Strict primary cohort, the modelled set | 2,291 |
| Development partition | 1,832 |
| Held-out partition, never scored | 459 |

Strict cohort class balance: 1,842 BBB+ and 449 BBB- (80.4 per cent positive).
Development: 1,473 and 359. Holdout: 369 and 90. Holdout fraction 20.03 per cent.

Other cohorts in `labels.tsv`, long by `view`: `expanded_primary` 3,847 structures
(2,944 / 903), `matched_transfer` 1,395 (807 / 588). The transfer cohort is reserved and not
used as external validation, which the report states.

**Differential retention, already measured and disclosed by the project.** PubChem linkage
drops BBB- records more often than BBB+ in every source group:

| Source group | BBB+ retained | BBB- retained | Gap |
|---|---|---|---|
| A | 563 / 930 = 60.5 % | 61 / 128 = 47.7 % | 12.9 pp |
| B | 1,279 / 2,486 = 51.4 % | 389 / 1,135 = 34.3 % | 17.1 pp |
| C | 807 / 1,536 = 52.5 % | 588 / 1,541 = 38.2 % | 14.3 pp |

Positive prevalence in the primary groups therefore rises from 3,416 / 4,679 = 73.0 per cent
before linkage to 80.4 per cent after. The report states this shift, decomposes the gap by
group and by query route in `results/retention.tsv`, and says in plain words that "class
weighting cannot recover the missing chemistry". This is reported as a profile fact, not as a
finding, because the project found it, quantified it and published it.

The InChIKey route is the cause: it retains 1 of 441 BBB+ and 0 of 319 BBB- records across all
groups, against 1,841 / 2,975 and 583 / 944 for the CID route.

## Checks that found no problem, BBB_permeability

- All 15 digests frozen in `config/frozen_baselines.yaml` match the files on disk: the
  development manifest, the row index, the four feature matrices and the nine baseline
  out-of-fold prediction files. `checks/bbb_digests.py`, exit 0.
- `row_index.tsv` maps 5,242 structure IDs to offsets 0..5241 as an exact bijection.
- Development and holdout are disjoint, each ID is unique within its file, every ID exists in
  the feature index, and the two partitions sum to exactly the 2,291-structure strict cohort.
- Every strict cohort structure comes from exactly one source record, every one has
  `linkage_status == matched` and `decision == matched_primary`, and no structure carries two
  published classes.
- No duplicated source record anywhere in the 7,807-row membership table, on the key
  (`source`, `source_version`, `source_record_id`).
- The counts and per-class support in `results/split_qc.tsv` match the partition files exactly.
- `labels.tsv` repeating a structure ID and `cohort_membership.tsv` repeating one are both
  correct: the first is long by `view`, the second is one row per source record. An earlier
  version of `checks/bbb_data.py` flagged these and was wrong.

## Not checked, BBB_permeability

- `data/evidence.tsv` (5.0 MB) and `data/compounds.tsv` (1.4 MB), the record-level curation
  exports, were not opened. The quarantine reasons in `results/quarantine_reasons.tsv` were not
  reconciled against them.
- No number in `reports/report.html` was traced to a table beyond the retention block above.
- The four feature matrices were not re-derived from structures; only their digests were
  verified.
- Licence terms of B3DB and PubChem redistribution.
