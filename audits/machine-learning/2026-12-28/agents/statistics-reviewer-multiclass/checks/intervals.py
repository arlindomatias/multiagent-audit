"""Intervals and paired tests from results/ tables only. Read-only.
Run from: $HOME/github/machine-learning/multiclass_cancer_classification
  $HOME/anaconda3/envs/multiclass-cancer/bin/python <this file>
Expected: accuracy Wilson intervals overlap for all six models; McNemar p >= 0.5 for every
pair; 1 of 121 and 2 of 121 errors reproduce the released difference.
"""
import itertools
import numpy as np, pandas as pd
from scipy.stats import binomtest
from sklearn.metrics import f1_score

cm = pd.read_csv("results/confusion_matrices.tsv", sep="\t")
rng = np.random.default_rng(1)
C = ["BRCA", "COAD", "KIRC", "LUAD", "PRAD"]

def wilson(k, n):
    ci = binomtest(int(k), int(n)).proportion_ci(method="wilson")
    return f"{k}/{n} [{ci.low:.3f}, {ci.high:.3f}]"

for m, d in cm.groupby("model", sort=False):
    M = d.pivot(index="true_class", columns="predicted_class", values="samples").loc[C, C].to_numpy()
    y = np.repeat(np.repeat(C, 5), M.ravel()); p = np.repeat(np.tile(C, 5), M.ravel())
    groups = [np.flatnonzero(y == c) for c in C]
    boot = []
    for _ in range(4000):
        s = np.concatenate([rng.choice(g, len(g)) for g in groups])
        boot.append(f1_score(y[s], p[s], labels=C, average="macro"))
    lo, hi = np.percentile(boot, [2.5, 97.5])
    print(f"{m}: macroF1 {f1_score(y,p,average='macro'):.4f} boot[{lo:.4f}, {hi:.4f}] acc {wilson(np.trace(M), M.sum())}")
    for i, c in enumerate(C):
        print(f"   {c} recall {wilson(M[i,i], M[i].sum())}  precision {wilson(M[i,i], M[:,i].sum())}")

# error counts per (true class, predicted) give the largest possible discordance between two models
err = {m: int(d.query("true_class != predicted_class").samples.sum()) for m, d in cm.groupby("model")}
print("errors", err)
print("McNemar exact, worst case (all errors of both discordant):")
for a, b in itertools.combinations(err, 2):
    n = err[a] + err[b]
    print(f"  {a} vs {b}: errors {err[a]},{err[b]} smallest p {binomtest(min(err[a],err[b]), n).pvalue:.3f};"
          f" nested-errors p {binomtest(0, max(abs(err[a]-err[b]),1)).pvalue if err[a]!=err[b] else 1.0:.3f}")

# SCI-202: a perfect model against the released logistic errors (1 KIRC of 22, 1 LUAD of 21)
print("P(resample holds neither logistic error):", round((21/22)**22 * (20/21)**21, 3), "> 0.025, so lower bound stays 0")
