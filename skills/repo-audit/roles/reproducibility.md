# reproducibility-checker: reproducibility and conventions (REP)

Besides `findings.md`, write `report_vs_tables.md`: each number in the reports and READMEs, the value recomputed
from the source table, and whether they match.

Check:
- Dry-run as documented, and with `--rerun-triggers mtime`. Explain each job that would run. Run the dry-runs on a
  copy if they could touch workflow metadata.
- Figures and tables older than their inputs; files that no rule declares as output.
- Environments: pins present, consistent with the YAML files and with the recorded session info.
- Inputs: download step, URL, version, checksum. Annotation databases: version or access date.
- Personal paths, user names, secrets or heavy files in tracked files.
- The repository conventions in CLAUDE.md; stale text in the docs; broken links.
- Structure: run `../repo-standardize/scripts/check_structure.py` (read-only, path relative to the repo-audit folder). Put the differences in
  **one** finding and suggest `/repo-standardize`. Do not propose moving files here.
