# Audits

Reports of the audits made with this skill, in `audits/<repository>/<project>/<date>/`. Start with the `README.md` of each date.

| Repository | Project | Date | Audited commit | Report |
|---|---|---|---|---|
| omics-analyses | `bulk-rna-seq` (8 projects) | 2026-12-14 | see the report | [report](omics-analyses/bulk-rna-seq/2026-12-14/README.md) |
| omics-analyses | `proteomics` | 2026-12-18 | `a5f4aa4` of the former `proteomics` repository | [report](omics-analyses/proteomics/2026-12-18/README.md) |
| machine-learning | all three projects | 2026-12-28 | `ef955bd` | [report](machine-learning/2026-12-28/README.md) |

Notes:

- Both audits were made before the projects were joined in `omics-analyses`. Inside the files, paths such as `audit/<date>/...` and
  `results/...` refer to the repository as it was then (`bulk-rna-seq` or `proteomics`). To run a check script again, adapt the path.
- The old commit hashes of the imported repositories are matched to the new ones in [COMMITS.md](omics-analyses/COMMITS.md).
- The findings describe the audited commit. The plan and progress of the fixes are in section 9 of each report. Results quoted there
  may have been corrected or withdrawn since: the current ones are in the project itself.
- Only audits of public repositories with public data are stored here.
- The `machine-learning` audit covers all three projects of that repository at once, so it has
  no `<project>/` level. The four `BBB_permeability` roles were carried out by the orchestrator,
  because every delegated agent whose prompt described that project was refused by the model
  safety classifier as `[bio]`, a false positive. Those four files have had no second reader.
