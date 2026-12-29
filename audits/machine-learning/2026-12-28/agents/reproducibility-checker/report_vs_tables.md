# Numbers in reports and READMEs against source tables

Automated, `checks/report_numbers.py`: decimals with 3 or more places. It tests presence in the project tables, not the cell they belong to.

| Report | Numbers checked | Unmatched |
|---|---|---|
| brca report.html | 644 | 0 |
| multiclass report.html | 77 | 0 |

Hand checked, multiclass:

| Claim | Where | Source value | Match |
|---|---|---|---|
| 560 / 120 / 121 samples | report, records | split_summary.tsv | yes |
| MLP misses 1, logistic 2 of 121 | report | accuracy 0.991736, 0.983471 | yes |
| Every model above macro F1 0.97 | report | minimum 0.972782 | yes |
| Difference +0.0068, interval 0 to 0.0211 | report, initial_comparison.md | primary_contrast.tsv | yes |
| Macro F1 and accuracy tables | three comparison records | model_comparison.tsv | yes |
| Per-class tables | three comparison records | per_class_metrics.tsv | yes (spot check) |
| Autoencoder 36 epochs | reduction_training.md | reduction_validation.json: 31 | no, REP-001 |
| 168 pinned packages | README | pin file: 168 | yes |
| Python 3.13.9, sklearn 1.7.2, TF 2.21.0, Keras 3.15.1 | README | pin and validation JSON | yes |

The brca README sample counts (1,100 tumor, 112 normal) were verified by data-auditor.
