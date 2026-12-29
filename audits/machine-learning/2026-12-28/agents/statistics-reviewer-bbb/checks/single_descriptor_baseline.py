# Run from: $HOME/github/machine-learning/BBB_permeability
# Needs: export DATA=/mnt/sda2/HD/Datasets
# Interpreter: $HOME/anaconda3/envs/multiclass-cancer/bin/python -I
#
# Question: how much of the project's discrimination needs a model at all?
# Each of the 12 FS01 descriptors is used raw, with no fitting, as a score for
# BBB+ on the same 1,832 development structures the project reports. The sign
# is chosen per descriptor so AUC >= 0.5; that costs one bit of label
# information and is the most generous reading of a no-model baseline.
#
# Expected: a table of 12 single-descriptor AUCs, then the project's own
# nested-CV AUCs for comparison. Nothing is fitted and nothing is written.

import os
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.metrics import roc_auc_score

snap = Path(os.environ["DATA"]) / "BBB_permeability" / "phase2-2026-12-18-v1"
dev = pd.read_csv(snap / "validation" / "development.tsv", sep="\t", keep_default_na=False)
matrix = np.load(snap / "features" / "FS01.npy", mmap_mode="r", allow_pickle=False)
names = (pd.read_csv("data/feature_dictionary.tsv", sep="\t", keep_default_na=False)
         .query("feature_set == 'FS01'").sort_values("column_index").feature_name.tolist())

X = np.asarray(matrix[dev.row_index.to_numpy()], dtype=float)
y = dev.y.to_numpy()
print(f"{len(y)} development structures, {y.sum()} BBB+ ({y.mean():.1%}), {len(y) - y.sum()} BBB-")
print(f"FS01 has {X.shape[1]} columns\n")

rows = []
for column, name in enumerate(names):
    auc = roc_auc_score(y, X[:, column])
    rows.append({"descriptor": name, "auc_raw": auc, "auc_best_sign": max(auc, 1 - auc)})
table = pd.DataFrame(rows).sort_values("auc_best_sign", ascending=False)
print(table.to_string(index=False, float_format="%.4f"))

nested = pd.read_csv("results/nested_comparison.tsv", sep="\t")
best = nested.loc[nested.delta_brier.idxmin()]
print(f"\nBest single descriptor, no model:  AUC {table.auc_best_sign.max():.4f} "
      f"({table.iloc[0].descriptor})")
print(f"Project selected model {best.model}/{best.representation}: AUC {best.roc_auc:.4f}")
print(f"Highest nested AUC in the grid:     {nested.roc_auc.max():.4f} "
      f"({nested.loc[nested.roc_auc.idxmax()].model}/"
      f"{nested.loc[nested.roc_auc.idxmax()].representation})")
