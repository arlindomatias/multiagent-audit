"""Run from multiclass_cancer_classification/ with DATA set, using the multiclass-cancer python.
Expected: 801 rows, 20531 features, 0 non-finite, 0 duplicate rows or IDs, manifest covers 801
IDs once, class counts matching the manifest, results/split_summary.tsv consistent."""
import hashlib, json, os
from pathlib import Path
import numpy as np, pandas as pd

d = Path(os.environ["DATA"]) / "multiclass_cancer_classification"
x = pd.read_csv(d / "data.csv", index_col=0)
y = pd.read_csv(d / "labels.csv", index_col=0)["Class"]
v = x.to_numpy(float)
print("shape", x.shape, "non-finite", (~np.isfinite(v)).sum(), "dup ids", x.index.duplicated().sum(), y.index.duplicated().sum(),
      "same set", set(x.index) == set(y.index), "same order", list(x.index) == list(y.index))
print("classes", y.value_counts().to_dict())
print("duplicate rows", x.duplicated().sum(), "rows equal at 3 decimals", x.round(3).duplicated().sum())
print("min", v.min(), "max", v.max(), "zero fraction", (v == 0).mean(), "all-zero cols", (v == 0).all(0).sum(),
      "constant cols", (v.max(0) == v.min(0)).sum())
print("dup columns (values)", x.T.duplicated().sum(), "of which nonzero", x.loc[:, (v != 0).any(0)].T.duplicated().sum())
c = np.corrcoef(v); np.fill_diagonal(c, -1)
print("max between-sample Pearson r", c.max(), "pairs r>0.99", (c > 0.99).sum() // 2)
tot = v.sum(1); print("row sums min/median/max", tot.min(), np.median(tot), tot.max())
m = json.loads(Path("data/split_manifest.json").read_text())
allids = []
for n, p in m["partitions"].items():
    ids = p["sample_ids"]; allids += ids
    got = y.loc[ids].value_counts().to_dict()
    print(n, len(ids), p["count"], got, "match", got == p["class_counts"])
print("manifest ids", len(allids), "unique", len(set(allids)), "covers", set(allids) == set(x.index))
print("manifest source checksums match", all(hashlib.sha256((d / f).read_bytes()).hexdigest() == h for f, h in m["source_checksums"].items()))
