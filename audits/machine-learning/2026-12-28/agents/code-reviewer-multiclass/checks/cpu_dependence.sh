# COD-203. Run from anywhere, after setup_copy.sh, on a machine with 8 CPUs.
# Expected: cpus=0-7 gives epoch 31, codes b0ec3e9d1dd403ef (the released encoder);
# cpus=0-1 gives epoch 30, codes 49f580f5d03b25d3; "det" changes neither.
export DATA=/mnt/sda2/HD/Datasets
C=$HOME/github/multiagent-audit/audits/machine-learning/2026-12-28/agents/code-reviewer-multiclass/checks
cd /tmp/opencode/code-reviewer-multiclass/repo/multiclass_cancer_classification
for cpus in 0-7 0-1 0-1; do for mode in "" det; do
  echo "cpus=$cpus $mode $(taskset -c $cpus $HOME/anaconda3/envs/multiclass-cancer/bin/python -B $C/autoencoder_determinism.py $mode 2>/dev/null | tail -1)"
done; done
