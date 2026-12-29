# Run from: $HOME/github/machine-learning/brca_tumor_normal_classification (read-only)
#   $HOME/anaconda3/envs/multiclass-cancer/bin/python -I <path>/vis_numbers.py
# Expected: 30 embedded = 30 files on disk, 0 unused; confusion tables match predictions (12/12);
# 8 models with specificity interval [1, 1] but Wilson lower 0.898; rf weight max > 1;
# genes whose "Favors" colour is opposite to log2FC; copy-number n = Metastasis 7, Primary ~1.1k.
import base64, glob, hashlib, re
import pandas as pd
R = "results/classification/"
s = open("reports/report.html").read()
emb = {hashlib.md5(base64.b64decode(b)).hexdigest() for b in re.findall(r'<img src="data:image/png;base64,([^"]+)"', s)}
disk = {hashlib.md5(open(f, "rb").read()).hexdigest() for f in glob.glob("plots/**/*.png", recursive=True)}
print("embedded", len(emb), "disk", len(disk), "unused", len(disk - emb), "unknown", len(emb - disk))

mc = pd.read_csv(R + "model_comparison.tsv", sep="\t").set_index("model")
ok = 0
for m in mc.index:
    p = pd.read_csv(R + m + "_predictions.tsv", sep="\t")
    c = pd.read_csv(R + m + "_confusion_matrix.tsv", sep="\t")
    ok += all(((p.actual == r.actual) & (p.predicted == r.predicted)).sum() == r.N for r in c.itertuples())
print("confusion matrices matching predictions", ok, "/", len(mc))

b = pd.read_csv(R + "bootstrap_ci.tsv", sep="\t")
b = b[b.metric.isin(["specificity", "balanced_accuracy"])]
for r in b.itertuples():
    print(f"{r.model:18s}{r.metric:18s}{r.estimate:.3f} [{r.lower:.3f}, {r.upper:.3f}] wilson_spec_lower={mc.loc[r.model].specificity_wilson_lower:.3f}")

for m in ["rf", "rf_balanced"]:
    print(m, "max weight", pd.read_csv(R + m + "_genes.tsv", sep="\t").weight.max())

fc = pd.read_csv("results/feature_selection/top_genes_full_cohort.tsv", sep="\t").set_index("feature_id").log2_fold_change
for m in ["svm_linear", "lasso", "elastic_net"]:
    g = pd.read_csv(R + m + "_genes.tsv", sep="\t").head(20)
    bad = [(r.symbol, round(r.weight, 3), round(fc[r.feature_id], 2)) for r in g.itertuples()
           if r.feature_id in fc and (r.weight > 0) != (fc[r.feature_id] > 0)]
    print(m, "opposite sign (symbol, weight, log2FC):", bad)

e = pd.read_csv("results/enrichment/reactome.tsv", sep="\t")
print("pathways", len(e), "GeneRatio denominators", set(e.GeneRatio.str.split("/").str[1]))
cn = pd.read_csv("results/copy_number/per_sample.tsv", sep="\t")
print(cn.groupby("type_code").frac_genome_altered.agg(["count", "median"]))
