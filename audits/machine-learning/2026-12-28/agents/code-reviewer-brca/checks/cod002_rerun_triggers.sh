# Run from: the repository root $HOME/github/machine-learning
# Command: bash <this file>   (copies to /tmp; dry-runs only)
# Expected: 'Nothing to be done' for baseline and helper edits; only report + all after the config change
set -e
W=$(mktemp -d /tmp/opencode/cod002.XXXX); B=brca_tumor_normal_classification; trap 'rm -rf "$W"' EXIT
cp -a scripts $W/; mkdir -p $W/$B/.snakemake
cp -a $B/{Snakefile,config.yaml,data,results,reports,logs,plots} $W/$B/
cp -a $B/.snakemake/metadata $W/$B/.snakemake/
cd $W/$B; export DATA=/mnt/sda2/HD/Datasets
run(){ echo "== $1"; $HOME/anaconda3/envs/genomic-variants/bin/snakemake -n --use-conda --conda-frontend conda --rerun-triggers mtime params input code 2>&1 | grep -E "^(rule |    reason|Nothing)|^[a-z_]+ +[0-9]+$"; }
run baseline
cp -p config.yaml c.bak
sed -i 's/^seed: 33/seed: 1/; s/test_fraction: 0.3/test_fraction: 0.5/; s/ntree: 500/ntree: 50/' config.yaml; run config-changed
cp -p c.bak config.yaml
for f in 00_common.R inputs/tcga.R; do cp -p ../scripts/classification/$f c.bak; echo "# edit" >> ../scripts/classification/$f; run "edit $f"; cp -p c.bak ../scripts/classification/$f; done
