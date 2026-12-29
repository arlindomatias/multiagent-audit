"""Small baselines and resplit check on the raw matrix. Read-only; writes nothing.
Run from: $HOME/github/machine-learning/multiclass_cancer_classification
  DATA=/mnt/sda2/HD/Datasets $HOME/anaconda3/envs/multiclass-cancer/bin/python <this file>
Expected: majority macro F1 0.108; one-gene tree 0.585; centroid on all raw features 0.986; logistic on
10 top-variance genes 0.950. Resplit means: logistic 0.998, 0.23 errors. See SCI-201, SCI-202. About 15 min.
"""
import json, os
import numpy as np, pandas as pd
from sklearn.feature_selection import f_classif
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import StratifiedShuffleSplit
from sklearn.neighbors import NearestCentroid
from sklearn.preprocessing import StandardScaler
from sklearn.tree import DecisionTreeClassifier

root = os.environ["DATA"] + "/multiclass_cancer_classification/"
X = pd.read_csv(root + "data.csv", index_col=0)
y = pd.read_csv(root + "labels.csv", index_col=0)["Class"].loc[X.index]
X, ids = X.to_numpy(np.float32), X.index
man = json.load(open("data/split_manifest.json"))["partitions"]
y = y.to_numpy()
tr, va, te = [ids.get_indexer(man[p]["sample_ids"]) for p in ("train", "validation", "test")]

def top_var(train, k):
    return np.argsort(-X[train].var(axis=0), kind="stable")[:k]

def top_f(train, k, cols):
    F = f_classif(X[train][:, cols], y[train])[0]
    return cols[np.argsort(-np.nan_to_num(F), kind="stable")[:k]]

def run(train, test):
    out = {}
    def add(name, pred):
        out[name] = (f1_score(y[test], pred, average="macro", zero_division=0),
                     accuracy_score(y[test], pred), int((pred != y[test]).sum()))
    def lr(cols, C):
        s = StandardScaler().fit(X[train][:, cols])
        m = LogisticRegression(C=C, max_iter=5000).fit(s.transform(X[train][:, cols]), y[train])
        add_pred = m.predict(s.transform(X[test][:, cols])); return add_pred
    nz = np.flatnonzero(X[train].std(axis=0) > 0)
    add("majority", np.full(len(test), pd.Series(y[train]).mode()[0]))
    # one gene, tree with 5 leaves (4 thresholds); gene chosen by training fit
    g = top_f(train, 200, nz)
    scores = [DecisionTreeClassifier(max_leaf_nodes=5, random_state=42).fit(X[train][:, [j]], y[train])
              .score(X[train][:, [j]], y[train]) for j in g]
    j = [g[int(np.argmax(scores))]]
    add("one gene, 4 thresholds", DecisionTreeClassifier(max_leaf_nodes=5, random_state=42)
        .fit(X[train][:, j], y[train]).predict(X[test][:, j]))
    add("centroid, all 20531 raw", NearestCentroid().fit(X[train], y[train]).predict(X[test]))
    v = top_var(train, 1000)
    add("centroid, 1000 var raw", NearestCentroid().fit(X[train][:, v], y[train]).predict(X[test][:, v]))
    add("logistic C=0.01, 1000 var", lr(v, 0.01))
    add("logistic C=1, 10 top-variance", lr(top_var(train, 10), 1.0))
    add("logistic C=1, 10 top-F", lr(top_f(train, 10, nz), 1.0))
    add("logistic C=1, 5 top-F", lr(top_f(train, 5, nz), 1.0))
    add("logistic C=1, 10 random genes", lr(np.random.default_rng(0).choice(nz, 10, replace=False), 1.0))
    return out

print("=== frozen split: macro F1, accuracy, errors")
for label, test in (("validation", va), ("test", te)):
    print("--", label)
    for k, v in run(tr, test).items():
        print(f"{k:32s} {v[0]:.4f} {v[1]:.4f} {v[2]}")

print("=== 30 stratified 560/121 resplits of all 801 samples: macro F1 mean, min, max; errors mean")
res = {}
for train, test in StratifiedShuffleSplit(30, train_size=560, test_size=121, random_state=0).split(X, y):
    for k, v in run(train, test).items():
        res.setdefault(k, []).append(v)
for k, v in res.items():
    a = np.array(v)
    print(f"{k:32s} {a[:,0].mean():.4f} {a[:,0].min():.4f} {a[:,0].max():.4f} {a[:,2].mean():.2f}")
