# Run from anywhere. Makes a fresh copy without conda environments (they exceed the /tmp quota).
# Expected output: size of the copy, about 12M.
R=$HOME/github/machine-learning; W=/tmp/opencode/code-reviewer-multiclass
rm -rf $W/repo; mkdir -p $W/repo
tar -C $R -cf - --exclude='.snakemake/conda' --exclude='.snakemake/conda-archive' --exclude=__pycache__ \
  multiclass_cancer_classification scripts/expression_classification scripts/html_report.py scripts/envs | tar -C $W/repo -xf -
du -sh $W
