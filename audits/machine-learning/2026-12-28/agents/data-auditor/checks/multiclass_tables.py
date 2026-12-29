"""Run from multiclass_cancer_classification/ with the multiclass-cancer python.
Expected: confusion matrices rebuild macro F1 and accuracy of model_comparison.tsv, row sums equal
test class counts, and every 6-decimal value in reports/*comparison.md exists in results/."""
import re, glob
import numpy as np, pandas as pd
c = pd.read_csv("results/confusion_matrices.tsv", sep="\t"); print(c.head(3).to_string())
p = pd.read_csv("results/per_class_metrics.tsv", sep="\t")
m = pd.read_csv("results/model_comparison.tsv", sep="\t")
vals = []
for t in (p, m, pd.read_csv("results/primary_contrast.tsv", sep="\t")):
    vals += t.select_dtypes("number").to_numpy().ravel().tolist()
vals = np.array(vals, float)
for f in sorted(glob.glob("reports/*comparison.md")):
    nums = re.findall(r"-?\d\.\d{4,}", open(f).read())
    miss = [n for n in nums if not (np.abs(vals - float(n)) <= max(0.51 * 10 ** -len(n.split(".")[1]), 1e-12)).any()]
    print(f, len(nums), "unmatched", miss)
for (stage, model), g in c.groupby(["stage", "model"], sort=False):
    t = g.pivot(index="true_class", columns="predicted_class", values="samples")
    a = t.to_numpy()
    f1 = 2 * np.diag(a) / (a.sum(0) + a.sum(1))
    row = m[(m.stage == stage) & (m.model == model)].iloc[0]
    print(model, "support", a.sum(1).tolist(), "f1 ok", np.isclose(f1.mean(), row.macro_f1), "acc ok", np.isclose(np.trace(a) / a.sum(), row.accuracy))
