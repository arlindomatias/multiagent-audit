# COD-202. Run from anywhere, after setup_copy.sh.
# Expected: first dry-run "Nothing to be done"; second plans split, preprocess, 3 train, 3 evaluate.
cd /tmp/opencode/code-reviewer-multiclass/repo/multiclass_cancer_classification
S=$HOME/anaconda3/envs/genomic-variants/bin/snakemake
$S -n --rerun-triggers mtime input code params 2>&1 | grep -E "Nothing|^(split|preprocess|train|evaluate|figures|total) "
echo "# comment" >> ../scripts/expression_classification/figures.py
$S -n --rerun-triggers mtime input code params 2>&1 | grep -E "Nothing|^(split|preprocess|train|evaluate|figures|total) "
