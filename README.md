# Multi-agent audit

A [Claude Code](https://code.claude.com) skill that audits a data-analysis repository with several specialised
agents. It generalises the audit of the bulk RNA-seq projects of [omics-analyses](https://github.com/arlindomatias/omics-analyses) (2026-12-14), so
the same method can be used in other repositories.

## How it works

| Phase | Who | Output |
|---|---|---|
| 0. Scope | Orchestrator | Projects, team, domain checklists |
| 1. Parallel review | `code-reviewer`, `data-auditor`, `figure-reviewer`, `reproducibility-checker` | `agents/<agent>/findings.md` and check scripts |
| 2. Scientific review | `statistics-reviewer`, using the results of `code-reviewer` and `data-auditor` | Findings and missing analyses |
| 3. Verification | Orchestrator re-runs the critical checks and merges duplicates | `README.md` of the audit |
| 4. Decisions | User | Recorded in the report |
| 5. Remediation | Only after approval, in verified stages | Fixes and progress |

Phases 0 to 4 are read-only: they change nothing in the audited project. Audits of public repositories are stored here, in
[`audits/`](audits/README.md); those of private repositories or unpublished data stay in the audited repository.

## Install and use

```bash
./install.sh     # links skills/repo-audit into ~/.claude/skills
```

Then open Claude Code in the repository to audit and type `/repo-audit` (optionally with the scope or priority).
An update of this repository applies to every project at once.

## Audits

| Audit | Date |
|---|---|
| [bulk-rna-seq](audits/omics-analyses/bulk-rna-seq/2026-12-14/README.md) | 2026-12-14 |
| [proteomics](audits/omics-analyses/proteomics/2026-12-18/README.md) | 2026-12-18 |

## Contents (`skills/repo-audit/`)

| Path | Contents |
|---|---|
| `SKILL.md` | Orchestrator instructions |
| `roles/` | One brief per agent |
| `domains/` | Checklists by type of analysis: differential omics, spatial and single cell, microbiome, spatial epidemiology, machine learning, variant calling |
| `templates/` | Finding format, severity scale and final report |
| `scripts/check_findings.py` | Checks the format of the findings and counts them by severity |

Only the differential omics checklist comes from completed audits. The others are starting points, to be revised
with what each audit finds.

## License

[MIT](LICENSE) © 2026 Arlindo César Matias Pereira.
