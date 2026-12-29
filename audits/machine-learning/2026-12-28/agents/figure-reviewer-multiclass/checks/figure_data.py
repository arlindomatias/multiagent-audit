# Run from: $HOME/github/machine-learning/multiclass_cancer_classification
#   DATA=/mnt/sda2/HD/Datasets $HOME/anaconda3/envs/multiclass-cancer/bin/python -B <this file>
# Read-only on the repository. Expected: calibration bins mostly with very few samples; recomputed
# macro F1 equal to results/model_comparison.tsv; MLP best epoch 14 of 26 for the selected candidate.
import sys, json
from pathlib import Path
import numpy as np, pandas as pd
from sklearn.metrics import roc_auc_score, average_precision_score, f1_score
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path("../scripts").resolve()))
from expression_classification.predict import all_probabilities
from expression_classification.project import load_config, load_expression, load_preprocessor, partition, read_manifest

p = Path(".").resolve()
cfg = load_config(p)
X, y = load_expression(p, cfg)
m = read_manifest(p, cfg)
tx, ty = partition(X, y, m, "test")
P = all_probabilities(p, load_preprocessor(p).transform(tx))
C = list(cfg["dataset"]["classes"])
tab = pd.read_csv("results/model_comparison.tsv", sep="\t").set_index("model")
print("== macro F1 recomputed, table, wrong samples")
for k, v in P.items():
    pred = v.idxmax(axis=1)
    print(k, round(f1_score(ty, pred, average="macro"), 6), round(tab.macro_f1[k], 6), int((pred != ty).sum()))
print("== (AUC, AP)")
for c in C:
    b = (ty == c).astype(int)
    print(c, "n=%d" % b.sum(), {k: (round(float(roc_auc_score(b, v[c])), 5), round(float(average_precision_score(b, v[c])), 4)) for k, v in P.items()})
print("== calibration bin counts (10 uniform bins)")
tot = []
for c in C:
    for k, v in P.items():
        n = np.histogram(v[c], bins=10, range=(0, 1))[0]
        tot += list(n[n > 0])
        print(c, k, n.tolist())
tot = np.array(tot)
print("nonempty bins", len(tot), "1 sample", (tot == 1).sum(), "<=3", (tot <= 3).sum(), "<10", (tot < 10).sum())
print("== histogram (20 bins): bars fully covered by a later-drawn model")
names = list(P)
total = {k: [0, 0] for k in names}
for c in C:
    H = np.array([np.histogram(P[k][c], bins=20, range=(0, 1))[0] for k in names])
    for i, k in enumerate(names):
        nz = H[i] > 0
        cov = (H[i + 1:][:, nz] >= H[i, nz]).any(axis=0).sum() if i + 1 < len(names) else 0
        total[k][0] += int(cov)
        total[k][1] += int(nz.sum())
print("covered/total", total)
d = json.loads(Path("artifacts/initial/mlp/metadata.json").read_text())
print("== mlp candidates")
for cand in d["candidates"]:
    h = cand["history"]
    print(cand["config"]["learning_rate"], "epochs", len(h["loss"]), "best", int(np.argmin(h["val_loss"])) + 1,
          "first loss", h["loss"][0], "val range", min(h["val_loss"]), max(h["val_loss"]))
