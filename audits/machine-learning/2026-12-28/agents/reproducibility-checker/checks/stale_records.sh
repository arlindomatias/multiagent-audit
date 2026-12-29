#!/bin/sh
# Run from multiclass_cancer_classification/: sh <this file>
# Expected: documented digests in reports/*.md, each followed by "current" or "NOT FOUND".
current=$(sha256sum reports/*.json artifacts/preprocessing.joblib artifacts/*/*/model.* artifacts/reduction/*/classifier/model.joblib | cut -c1-64)
for f in reports/*.md; do
  grep -oE '\b[0-9a-f]{64}\b' "$f" | sort -u | while read -r h; do
    case "$current $(sha256sum data/split_manifest.json)" in *"$h"*) s=current;; *) s="NOT FOUND";; esac
    echo "$f ${h%${h#????????}} $s"
  done
done
grep -nE '2\.22\.1|3\.16\.0|\.\./results/.*json|_2b31dea12a71|selected 36' reports/*.md
