# Multi-agent audit

A [Claude Code](https://code.claude.com) skill that audits a data-analysis repository with several specialised
agents. It generalises the audit of [bulk-rna-seq](https://github.com/arlindomatias/bulk-rna-seq) (2026-12-14), so
the same method can be used in other repositories.

## How it works

| Phase | Who | Output |
|---|---|---|
| 0. Scope | Orchestrator | Projects, team, domain checklists |
| 1. Parallel review | A1 code, A2 data, A4 figures, A5 reproducibility | `agents/<agent>/findings.md` and check scripts |
| 2. Scientific review | A3, using the results of A1 and A2 | Findings and missing analyses |
| 3. Verification | Orchestrator re-runs the critical checks and merges duplicates | `audit/<date>/README.md` |
| 4. Decisions | User | Recorded in the report |
| 5. Remediation | Only after approval, in verified stages | Fixes and progress |

Phases 0 to 4 are read-only: they write only to `audit/<date>/` in the audited repository.

## Install and use

```bash
./install.sh     # links skills/repo-audit into ~/.claude/skills
```

Then open Claude Code in the repository to audit and type `/repo-audit` (optionally with the scope or priority).
An update of this repository applies to every project at once.

## Contents (`skills/repo-audit/`)

| Path | Contents |
|---|---|
| `SKILL.md` | Orchestrator instructions |
| `roles/` | One brief per agent |
| `domains/` | Checklists by type of analysis: differential omics, spatial and single cell, microbiome, spatial epidemiology, machine learning, variant calling |
| `templates/` | Finding format, severity scale and final report |
| `scripts/check_findings.py` | Checks the format of the findings and counts them by severity |

Only the differential omics checklist comes from a completed audit. The others are starting points, to be revised
with what each audit finds.

## License

[MIT](LICENSE) © 2026 Arlindo César Matias Pereira.
