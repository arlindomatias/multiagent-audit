# Run from: $HOME/github/machine-learning/BBB_permeability
# Needs: export DATA=/mnt/sda2/HD/Datasets
# Interpreter: $HOME/anaconda3/envs/multiclass-cancer/bin/python -I
# Expected: every frozen digest in config/frozen_baselines.yaml matches the file
# on disk. Any MISMATCH or MISSING is a finding.

import hashlib
import os
import sys
from pathlib import Path

import yaml

snap = Path(os.environ["DATA"]) / "BBB_permeability" / "phase2-2026-12-18-v1"
frozen = yaml.safe_load(open("config/frozen_baselines.yaml"))["frozen_baselines"]

targets = {
    "development": snap / "validation" / "development.tsv",
    "index": snap / "features" / "row_index.tsv",
}
for name, digest in frozen["matrices"].items():
    targets[f"matrix {name}"] = snap / "features" / f"{name}.npy"
for name in frozen["predictions"]:
    model, rep = name.rsplit("_", 1)
    targets[f"oof {name}"] = snap / "validation" / "oof" / "scaffold" / model / f"{rep}.tsv"

expected = {"development": frozen["development"], "index": frozen["index"]}
expected.update({f"matrix {k}": v for k, v in frozen["matrices"].items()})
expected.update({f"oof {k}": v for k, v in frozen["predictions"].items()})

status = 0
for name, path in targets.items():
    want = expected[name]
    if not path.exists():
        print(f"MISSING  {name}  {path}")
        status = 1
        continue
    with open(path, "rb") as stream:
        got = hashlib.file_digest(stream, "sha256").hexdigest()
    if got == want:
        print(f"ok       {name}")
    else:
        print(f"MISMATCH {name}  config {want[:12]}  file {got[:12]}")
        status = 1

sys.exit(status)
