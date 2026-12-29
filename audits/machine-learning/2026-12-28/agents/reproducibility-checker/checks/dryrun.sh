#!/bin/sh
# Run from the repository root: DATA=/path/to/datasets sh <this file>
# Dry-runs on a copy under /tmp/opencode. --conda-prefix points at the real env folder, because the
# conda env hash includes its location. Expected: "Nothing to be done" four times; then KeyError 'DATA'.
R=$PWD; C=/tmp/opencode/reproducibility-checker/dryrun; S=$HOME/anaconda3/envs/genomic-variants/bin/snakemake
export PATH=$HOME/anaconda3/bin:$PATH
rm -rf $C; mkdir -p $C
tar -C $R -cf - --exclude=.snakemake/conda --exclude=expression.rds --exclude=data/models --exclude=BBB_permeability --exclude=.git . | tar -C $C -xf -
mkdir -p $C/brca_tumor_normal_classification/data/models
for f in brca_tumor_normal_classification/data/expression.rds $(ls brca_tumor_normal_classification/data/models/*); do truncate -r $f $C/$f; touch -r $f $C/$f; done
for p in brca_tumor_normal_classification multiclass_cancer_classification; do
  cd $C/$p
  for t in code mtime; do
    if [ $t = mtime ]; then x="--rerun-triggers mtime"; else x=""; fi
    echo "== $p $t"; $S -n --use-conda --conda-prefix $R/$p/.snakemake/conda $x 2>&1 | tail -1
  done
done
echo "== brca without DATA"; cd $C/brca_tumor_normal_classification; env -u DATA $S -n 2>&1 | grep -A1 KeyError
rm -rf $C
