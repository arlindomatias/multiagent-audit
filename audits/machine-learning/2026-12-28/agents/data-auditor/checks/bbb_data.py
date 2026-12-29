# Run from: $HOME/github/machine-learning/BBB_permeability
# Needs: export DATA=/mnt/sda2/HD/Datasets
# Interpreter: $HOME/anaconda3/envs/multiclass-cancer/bin/python -I
# Expected: every line ends in OK. Any FAIL is a finding.

import os
import sys
from pathlib import Path

import pandas as pd

snap = Path(os.environ["DATA"]) / "BBB_permeability" / "phase2-2026-12-18-v1"
status = 0


def check(label, ok, detail=""):
    global status
    print(f"{label}: {'OK' if ok else 'FAIL'} {detail}")
    if not ok:
        status = 1


index = pd.read_csv(snap / "features" / "row_index.tsv", sep="\t", keep_default_na=False)
labels = pd.read_csv(snap / "features" / "labels.tsv", sep="\t", keep_default_na=False)
member = pd.read_csv(snap / "features" / "cohort_membership.tsv", sep="\t", keep_default_na=False)
dev = pd.read_csv(snap / "validation" / "development.tsv", sep="\t", keep_default_na=False)
hold = pd.read_csv(snap / "validation" / "holdout_ids.tsv", sep="\t", keep_default_na=False)
qc = pd.read_csv("results/split_qc.tsv", sep="\t", keep_default_na=False)

print(f"index rows {len(index)}  labels rows {len(labels)}  membership rows {len(member)}")
print(f"development {len(dev)}  holdout {len(hold)}  sum {len(dev) + len(hold)}")

check("index structure_id unique", index.structure_id.is_unique)
check("index row_index is 0..n-1 bijection",
      sorted(index.row_index) == list(range(len(index))))
# labels.tsv is long by (view, structure_id): 2291 strict_primary, 3847 expanded_primary,
# 1395 matched_transfer. cohort_membership.tsv is one row per source record, so structure_id
# repeats there by design. Only the strict cohort must be one row per structure.
strict_labels = labels[labels.view == "strict_primary"]
check("strict_primary labels are one row per structure", strict_labels.structure_id.is_unique)
check("no strict structure carries two published classes",
      strict_labels.groupby("structure_id").published_class.nunique().max() == 1)
check("every development ID is in the index", dev.structure_id.isin(index.structure_id).all())
check("every holdout ID is in the index", hold.structure_id.isin(index.structure_id).all())
check("development and holdout are disjoint",
      not set(dev.structure_id) & set(hold.structure_id))
check("development IDs unique", dev.structure_id.is_unique)
check("holdout IDs unique", hold.structure_id.is_unique)
check("development row_index unique", dev.row_index.is_unique)

cohort = one = qc.query("design == 'cohort' and metric == 'structures'")
strict = int(cohort["count"].iloc[0])
check("development + holdout equals the strict cohort",
      len(dev) + len(hold) == strict, f"({len(dev)} + {len(hold)} vs {strict})")

for name, frame in (("development", dev),):
    counts = frame.y.value_counts().to_dict()
    print(f"{name} class counts {counts}")

qc_dev = qc.query("design == 'holdout' and partition == 'development' and metric == 'structures'")
qc_hold = qc.query("design == 'holdout' and partition == 'holdout' and metric == 'structures'")
check("split_qc development count matches the file",
      int(qc_dev["count"].iloc[0]) == len(dev))
check("split_qc holdout count matches the file",
      int(qc_hold["count"].iloc[0]) == len(hold))

for label, name in ((0, "BBB-"), (1, "BBB+")):
    row = qc.query("design == 'holdout' and partition == 'development' "
                   f"and metric == 'class_support' and detail == '{name}'")
    check(f"split_qc development {name} support matches the file",
          int(row["count"].iloc[0]) == int((dev.y == label).sum()),
          f"({int(row['count'].iloc[0])} vs {int((dev.y == label).sum())})")

strict_member = member[member.strict_primary == 1]
check("every strict cohort row is one source record per structure",
      strict_member.structure_id.is_unique,
      f"({len(strict_member)} rows, {strict_member.structure_id.nunique()} structures)")
check("every strict cohort row was matched, not quarantined",
      set(strict_member.linkage_status) == {"matched"},
      str(strict_member.linkage_status.value_counts().to_dict()))
check("no duplicate source record in the whole membership table",
      not member.duplicated(subset=["source", "source_version", "source_record_id"]).any())

sys.exit(status)
