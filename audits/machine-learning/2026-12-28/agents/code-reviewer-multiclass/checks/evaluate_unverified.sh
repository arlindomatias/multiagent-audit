# COD-201. Run from anywhere, after setup_copy.sh. Works on the copy only.
# Expected: evaluate.py exits 0 on a manifest whose test IDs are now 121 training IDs,
# and the record still reports the frozen manifest digest 2b31dea1...
export DATA=/mnt/sda2/HD/Datasets
PY=$HOME/anaconda3/envs/multiclass-cancer/bin/python
cd /tmp/opencode/code-reviewer-multiclass/repo/multiclass_cancer_classification
$PY - <<'P'
import json
m = json.load(open("data/split_manifest.json"))
m["partitions"]["test"]["sample_ids"] = m["partitions"]["train"]["sample_ids"][:121]
json.dump(m, open("data/split_manifest.json", "w"))
P
sha256sum data/split_manifest.json
$PY ../scripts/expression_classification/evaluate.py --project . --stage initial 2>&1 | tail -3
grep manifest_sha256 reports/initial_test_metrics.json
