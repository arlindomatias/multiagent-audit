# CLAUDE.md

Structure: none (tool repository)

Tool repository: two independent Claude Code skills (`repo-audit`, `repo-standardize`), no datasets, so the project layout (`data/`, `results/`, ...) does not apply.
- Audits of public repositories live here, in `audits/<repository>/<project>/<date>/` (user decision 2026-12-18; before, they were in the
  audited repository). This repository is public: audits of private repositories or unpublished data (e.g. flow-cytometry) never come here.
- After an audit, add general lessons to the matching `domains/` file. No unpublished results: this is meant to be shareable.
- After editing `check_findings.py`, test it on `audits/omics-analyses/bulk-rna-seq/2026-12-14`.
- `repo-standardize` (user request, 2026-12-18): must be usable without the audit agents; not every repository follows the standard. As a rule,
  notebook projects are self-contained, without a pipeline or Snakemake. `standard.md` is the single source of the standard; the global
  `~/.claude/CLAUDE.md` only points to it. It is public: no personal paths there.

