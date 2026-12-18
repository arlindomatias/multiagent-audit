# reproducibility-checker findings: reproducibility and conventions

Audited commit: a5f4aa4. CLAUDE.md line numbers refer to that commit; the file was untracked during the audit (REP-006). No Critical or High finding.

[REP-001] Agent: reproducibility-checker | Severity: Medium | Confidence: High
Category: docs
Projects affected: proteomics
Location: CLAUDE.md:95 ("No PRIDE accession is known"); README.md "Dataset"; script and file names (`ijms730741`)
Description: The dataset has a PRIDE accession, PXD017271, stated in the article itself. The repository says there is none, so the link to the raw files is lost, and the repository's own naming rule (use PXD when it exists, CLAUDE.md:84) is not met. The raw files could also test the undocumented assumption that replicates 1-2 and 3-4 are batches.
Evidence: Article section 4.8.2: "deposited to the ProteomeXchange Consortium via the PRIDE partner repository with the dataset identifier PXD017271". The PRIDE API (https://www.ebi.ac.uk/pride/ws/archive/v2/projects/PXD017271) returns the same title, public since 2020-05-27, CC0. It lists 180 raw files, 12 fractions for each of 15 samples, including 100-103 and 200-203.
Recommendation: Add PXD017271 to README, CLAUDE.md and the report design text. Renaming the script is optional.

[REP-002] Agent: reproducibility-checker | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: proteomics
Location: scripts/report.py:33-34 and the KEGG section; scripts/ACT_mcelroy_limma_ijms730741.R:357-361
Description: If KEGG is disabled or unreachable, the analysis finishes without error and leaves the previous `gsea_KEGG.csv` and dotplot in place. The report then presents the old KEGG results as results of the new run. It reads the file without checking `n_gsea_kegg`. The ORA table and the conditional GO plots can go stale by the same mechanism. The committed state is consistent; this is a risk for the next rerun. Not declaring these outputs is a user decision; the problem is the missing check.
Evidence: `python3 checks/stale_kegg_report.py` sets `run_kegg: false` and `n_gsea_kegg = NA` in a temporary copy. The report still states "12 KEGG pathways", embeds the dotplot, and does not print "KEGG GSEA was not run".
Recommendation: Delete the conditional outputs at the start of the R script, or make report.py use each optional table and plot only when run_summary.csv reports results for it.

[REP-003] Agent: reproducibility-checker | Severity: Medium | Confidence: High
Category: reproducibility
Projects affected: proteomics
Location: results/gsea_GO.csv, results/gsea_KEGG.csv; README.md "Current results"; report appendix
Description: The enrichment lists, which the report calls the clearest signal, change with the software environment while the protein results do not. The README and report do not say this (only CLAUDE.md does). KEGG is queried live, and neither its release nor the access date is recorded. GO is reproducible through the pins (org.Mm.eg.db 3.22.0, GO.db 3.22.0), but the report has no annotation section.
Evidence: `checks/enrichment_history.py`: between commits 277a619 (Bioconductor devel) and 3184f34 (pinned), the maximum logFC difference is 0.0 and both have 38 calls. GO terms go from 113 to 104 with 92 shared, and KEGG from 13 to 12. The enrichment calls in the script did not change between them. KEGG has not visibly drifted so far: on 2026-12-18 there are 294 testable pathways, as in the committed run, and set sizes are equal or 1 smaller (with org.Mm.eg.db 3.24.4).
Recommendation: Cache the KEGG annotation with its release and date, as bulk-rna-seq does, and show it in the appendix. State in README and report that terms near the cutoff depend on the software version.

[REP-004] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: docs
Location: scripts/report.py, "Sample similarity" text
Description: "Without correction the batch is the largest source of variation in the PCA" is fixed text with no number or table behind it, against the rule that report numbers come from tables. The statement is true today, but would stay in the report if the data or settings changed.
Evidence: `checks/pca_batch.R`: uncorrected PC1 = 34.0%; batch explains 84% of PC1 and group 4%. ACT_2 is intermediate (PC1 = -2.4; ACT_1 = -54.2).
Recommendation: Write the uncorrected PC1 share and its batch R2 to run_summary.csv and print them.

[REP-005] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Location: scripts/html_report.py; scripts/report.py:13; reports/sessionInfo.txt:6; reports/report.html:343
Description: `html_report.py` is called an "identical copy" of the bulk-rna-seq file (report.py:13) and "a copy with two fixes" (CLAUDE.md), and is now behind it. The bulk version (3d93aca, 2026-12-16) adds annotation snapshots, several session files and removal of the home path. Without the last one, the public report and sessionInfo.txt show a personal path with the user name and the private folder. Layout and numbers are not affected. The bulk copy in turn lacks the two fixes made here.
Evidence: `diff scripts/html_report.py ../bulk-rna-seq/scripts/html_report.py`; `git grep -n '/home/' -- reports`.
Recommendation: Merge both sets of changes into one version, replace the home path in sessionInfo.txt too, and rebuild the report.

[REP-006] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: docs
Location: CLAUDE.md:5, 6, 82, 100, 119, 147 at a5f4aa4
Description: CLAUDE.md is public, against the user's convention (`CLAUDE*` ignored). It names the private repository, two of its folders and one script. No secret, e-mail address or data was found in it. During this audit it was removed from tracking (commit 07e2e2a, 12:43, not made by reproducibility-checker), so the current tree is already corrected. The file stays in the public history.
Evidence: `git ls-tree a5f4aa4 CLAUDE.md`; `git show --stat 07e2e2a`. The local `origin/main` reference equals 07e2e2a. The private repository returns 404 to anonymous visitors.
Recommendation: Nothing more in the current tree. Rewriting history does not seem worth it for this content; the user decides.

[REP-007] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: docs
Location: CLAUDE.md, "Current dataset" and "Analysis script structure"
Description: Several statements are out of date or unsupported. (1) The model is given as `~ 0 + group`; the code uses `~ 0 + group + batch` (R:174). (2) GSEA is described on a "ranked logFC list"; the code ranks by signed -log10(P) (R:323). (3) It lists a cnetplot, which the script does not make. (4) Tissue is said to be collected after the Morris water maze; the article describes the proteomics animals as a small cohort (n = 4 per group) killed one day after the last MnBuOE injection "for immediate protein analysis". (5) `~/github/private/proteomics` and `~/github/private/rna_seq` no longer exist.
Evidence: lines cited; article section 4.8.1; `ls` of both folders fails.
Recommendation: Correct the five points.

[REP-008] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Location: README.md "Dataset" and "License"; config/config.yaml:15
Description: The input has no direct URL, checksum or download date, and its licence is not named. The file itself is authentic.
Evidence: https://www.mdpi.com/1422-0067/21/5/1867/s1 (zip) contains a byte-identical file, SHA-256 920fda61dda149de6cd05481bc9fa4605dc62e3bac6524246baa79de448aad2e. Crossref gives CC BY 4.0.
Recommendation: Record the URL, checksum and "CC BY 4.0" in the README.

[REP-009] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Location: Snakefile and README.md "Running"
Description: On a fresh clone the dry-run schedules all three rules, with or without `--rerun-triggers mtime`, because git does not keep file times. Here the trigger was `prepare.sh` being newer than `processed.csv`. A user who only wants the report would rerun everything, including the live KEGG query. In the working copy nothing would run, although Snakemake reports missing provenance for `prepare` and `limma_analysis`.
Evidence: `snakemake -n` in the clone: prepare, limma_analysis, report, all. After `snakemake --touch --cores 1` in that clone, `snakemake -n --rerun-triggers mtime` gives "Nothing to be done".
Recommendation: Mention `snakemake --touch` in the README.

[REP-010] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Location: env/limma.yaml, env/prepare.yaml, env/report.yaml; README.md "Running"
Description: limma.yaml and prepare.yaml have almost no versions, against the "pin versions" rule. The pin files protect Linux x86-64 runs, but any other solve gets current packages, which changes the enrichment (REP-003). report.yaml installs matplotlib, which no script uses. The README gives no Snakemake version (9.24.0 here).
Recommendation: Add the pinned versions to the YAML files, drop matplotlib, state the Snakemake version.

[REP-011] Agent: reproducibility-checker | Severity: Low | Confidence: High
Category: reproducibility
Location: config/config.yaml:8-9; scripts/ACT_mcelroy_limma_ijms730741.R:77, 90, 176, 183-184
Description: `groups.reference` and `groups.treatment` are read only by the report. The R script has Sham and ACT fixed in the code. Changing the config would relabel the report without changing the analysis.
Recommendation: Use the keys in the R script, or mark them as labels only.

[REP-012] Agent: reproducibility-checker | Severity: Cosmetic | Confidence: High
Category: docs
Location: repository layout; README.md:87; reports/report.html
Description: Accepted older layout, with no effect on results: `env/` instead of `envs/`, scripts not grouped by role, one R script per dataset. Also, the README clone command uses SSH, which fails for visitors without a GitHub key, and the report does not link to the companion bulk-rna-seq report.

## Checks that found no problem

- Numbers: 760 values recomputed, 0 mismatched (`report_vs_tables.md`).
- Report against repository: 15 embedded figures identical to `plots/*.png`; 15 code blocks, config and sessionInfo equal to the current files; every PNG in `plots/` is in the report (`checks/report_integrity.py`).
- Published page: the GitHub Pages file has the same SHA-256 as the committed report.
- File age: no output is older than its analysis inputs. The Snakefile text changed at 15:22 and the report was rebuilt at 15:24.
- Input: `processed.csv` has the same 5,514 identifiers and iBAQ values as Table S1 (maximum difference 0).
- Environments: 110 session packages match the limma pin file; the other 5 are base R. The README versions match. All 301 pinned package URLs answered 200.
- Secrets: no private key or common token pattern in any commit. Commit metadata holds the author's university e-mail.
- Heavy files: none; the largest input is 3.0 MB.
- Links: the report, both GitHub repositories, the DOI and rest.kegg.jp answered 200.
- Dry-run on a copy of the working folder: "Nothing to be done", with and without `--use-conda` and `--rerun-triggers mtime`.
- Dry-run on the clone after `snakemake --touch --cores 1`: "Nothing to be done" with `--rerun-triggers mtime`.

## Not checked

- The R pipeline and GSEA were not rerun (code-reviewer does this). The conda environments were not rebuilt.
- The PRIDE raw files were not downloaded, so acquisition dates are unknown.
- Secret search used known token patterns, not a dedicated scanner.

## Hand-offs

- code-reviewer: gseKEGG runs without a new `set.seed`, unlike gseGO (R:329, 358). Does its result depend on the GO step? See also REP-002 and REP-011.
- data-auditor: PXD017271 raw file headers could show acquisition dates and test the batch definition. Raw file totals differ less clearly than the missing values (MB: 100 = 4965, 101 = 5043, 102 = 5727, 103 = 6007, 200 = 5216, 201 = 5300, 202 = 5521, 203 = 5909). PRIDE has raw files for 15 of the 16 samples; 400 is missing and is outside the scope.
- statistics-reviewer: 38 proteins have P < 0.01, against about 52 expected by chance, and the smallest FDR is 0.65. The report gives the 52 but not the comparison. The README gives neither. Also: enrichment instability (REP-003), and ACT_2 intermediate on uncorrected PC1 (REP-004).
- figure-reviewer: none.
