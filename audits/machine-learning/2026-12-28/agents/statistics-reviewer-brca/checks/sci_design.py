# Run from brca_tumor_normal_classification/. Read-only, prints to stdout.
# python <path>/sci_design.py
# Expected: most errors by one model 9, so no McNemar pair can pass Holm over 66; BA lower
# bound from Wilson specificity about 0.95; plate-only rule far below the models;
# models' errors on mixed plates similar to all test samples.
import glob, itertools, pandas as pd, numpy as np
from scipy.stats import binomtest
R = "results/classification/"
P = {f.split("/")[-1][:-16]: pd.read_csv(f, sep="\t").set_index("sample_id") for f in sorted(glob.glob(R + "*_predictions.tsv"))}
s = pd.read_csv("data/train_test_split.csv").set_index("sample_id")
s["plate"] = s.index.str.split("-").str[5]
s["tss"] = s.index.str.split("-").str[1]
wrong = pd.DataFrame({m: d.predicted != d.actual for m, d in P.items()})
disc = {(a, b): int((wrong[a] ^ wrong[b]).sum()) for a, b in itertools.combinations(P, 2)}
a, b = max(disc, key=disc.get)
x, n = int((wrong[a] & ~wrong[b]).sum()), disc[a, b]
print("errors per model", wrong.sum().to_dict())
print("max discordant pair", a, b, n, "one-sided split", x, "p", binomtest(x, n).pvalue)
print("smallest possible p at that n", 2 * 0.5 ** n, "Holm first-step threshold", 0.05 / 66)
print("min discordant (all one way) needed", next(k for k in range(1, 60) if 2 * 0.5 ** k < 0.05 / 66))
for k, N in ((34, 34), (33, 34)):
    ci = binomtest(k, N).proportion_ci(method="wilson")
    print(f"specificity {k}/{N} Wilson [{ci.low:.3f},{ci.high:.3f}]")
for name, key in (("plate", "plate"), ("tss", "tss")):
    tr, te = s[s.set == "train"], s[s.set == "test"]
    has = set(tr[tr["class"] == "Normal"][key])
    call = te[key].isin(has)           # call Normal if the plate/site had a training normal
    sp = call[te["class"] == "Normal"].mean(); se = (~call)[te["class"] == "Tumor"].mean()
    print(f"{name}-only rule: sens {se:.3f} spec {sp:.3f} BA {(se+sp)/2:.3f}")
    rate = tr.assign(n=tr["class"] == "Normal").groupby(key).n.mean()
    sc = te[key].map(rate).fillna(tr["class"].eq("Normal").mean())
    from sklearn.metrics import roc_auc_score
    print(f"{name}-only AUC (training normal share): {roc_auc_score(te['class']=='Normal', sc):.3f}")
mixed = s.groupby("plate")["class"].nunique(); mixed = set(mixed[mixed == 2].index)
t = s.loc[wrong.index]; t = t[t.plate.isin(mixed)]
print("test on mixed plates:", t["class"].value_counts().to_dict())
for m in P:
    w = wrong.loc[t.index, m]
    print(m, "BA mixed plates %.3f" % (1 - (w[t["class"] == "Normal"].mean() + w[t["class"] == "Tumor"].mean()) / 2))
g = s.groupby("group"); pairs = [d for _, d in g if d["class"].nunique() == 2]
print("paired patients", len(pairs), "with a tumor on the normal's plate",
      sum(bool(set(d[d['class']=='Tumor'].plate) & set(d[d['class']=='Normal'].plate)) for d in pairs))
print("normal patients without a tumor:", sum(1 for _, d in g if set(d["class"]) == {"Normal"}))
cn = pd.read_csv("results/copy_number/per_sample.tsv", sep="\t")
print(cn.groupby("type_code").frac_genome_altered.agg(["count", "median"]))
