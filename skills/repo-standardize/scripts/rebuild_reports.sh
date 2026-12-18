#!/usr/bin/env bash
# Rebuild only reports/report.html of the pipeline projects; no other rule may run.
# Usage: SNAKEMAKE=/path/to/bin/snakemake rebuild_reports.sh <repository> [project ...]
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
smk="${SNAKEMAKE:-$(command -v snakemake)}"; py="$(dirname "$smk")/python"
cd "$1"; shift
if [ $# -eq 0 ]; then mapfile -t p < <(git ls-files | grep -E '(^|/)Snakefile$' | xargs -rn1 dirname); else p=("$@"); fi
# One project at a time: conda installations in parallel damage its package cache.
for x in "${p[@]}"; do
  grep -q 'reports/report.html' "$x/Snakefile" || { echo "$x: no report rule, skipped"; continue; }
  echo "== $x"; ( cd "$x" && "$py" "$here/smk_needed_envs.py" --cores 1 --use-conda --conda-frontend conda --rerun-triggers mtime \
    --allowed-rules report --forcerun report -- reports/report.html 2>&1 | grep -E 'Error|error|Exception|steps \(100%\)' ) || { echo "FAILED: $x"; exit 1; }
done
