"""Run from brca_tumor_normal_classification/ with the multiclass-cancer python (pandas).
Expected: 1212 samples (1100 Tumor, 112 Normal), unique ids, no patient in both sets."""
import glob
import pandas as pd
s = pd.read_csv("data/samples.csv"); t = pd.read_csv("data/train_test_split.csv"); f = pd.read_csv("data/features.csv")
print("samples", len(s), "unique ids", s.sample_id.nunique(), "patients", s.group.nunique())
print("class", s["class"].value_counts().to_dict(), "type_code", s.type_code.value_counts().to_dict())
m = s.merge(t, on="sample_id", suffixes=("", "_s"), validate="1:1")
print("split rows", len(t), "merged", len(m), "class/group agree", (m["class"] == m.class_s).all(), (m.group == m.group_s).all())
print(m.groupby(["set", "class"]).size().to_dict(), m.groupby("set").group.nunique().to_dict())
print("patients in both sets", (m.groupby("group").set.nunique() > 1).sum())
pc = s.groupby(["group", "class"]).size(); print("patients with >1 sample of one class", pc[pc > 1].to_dict())
g = s.groupby("group")["class"].agg(set); print("tumor-only, normal-only, both", sum(x == {"Tumor"} for x in g), sum(x == {"Normal"} for x in g), sum(len(x) == 2 for x in g))
print("06 samples", m[m.type_code == 6][["sample_id", "set"]].values.tolist())
print("features", len(f), "unique id", f.feature_id.nunique(), "dup symbols", f.symbol.duplicated().sum(), f[f.symbol.duplicated(keep=False)].symbol.unique()[:10],
      "numeric symbols", f.symbol.astype(str).str.fullmatch(r"\d+").sum(), "date-like", f.symbol.astype(str).str.fullmatch(r"\d{1,2}-[A-Z][a-z]{2}").sum())
ids = set(t[t.set == "test"].sample_id)
for p in sorted(glob.glob("results/classification/*_predictions.tsv")):
    d = pd.read_csv(p, sep="\t")
    if set(d.sample_id) != ids or len(d) != len(ids): print("MISMATCH", p, len(d))
print("test n", len(ids), "prediction files", len(glob.glob("results/classification/*_predictions.tsv")))
cn = pd.read_csv("results/copy_number/per_sample.tsv", sep="\t"); print("copy number", cn.shape, list(cn.columns))
