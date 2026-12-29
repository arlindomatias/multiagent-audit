"""COD-203. Run from the project copy made by setup_copy.sh:
  export DATA=/mnt/sda2/HD/Datasets
  python <this file> [det]
Run twice without and twice with "det". Expected: with "det" both runs print the same line."""
import hashlib, sys
sys.path.insert(0, "../scripts")
import numpy as np, tensorflow as tf
if "det" in sys.argv:
    tf.config.experimental.enable_op_determinism()
from pathlib import Path
from expression_classification.project import *
from expression_classification.training import AutoencoderReducer

project = Path(".").resolve()
config = load_config(project)
features, labels = load_expression(project, config)
train, y = partition(features, labels, read_manifest(project, config), "train")
x = load_preprocessor(project).transform(train)
reducer = AutoencoderReducer(50).fit(x, encode_labels(y))
codes = reducer.transform(x).to_numpy()
print("epoch", reducer.selected_epoch_, "codes", hashlib.sha256(codes.tobytes()).hexdigest()[:16])
