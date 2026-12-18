# Repository audit: 2026-12-18

Multi-agent audit of `proteomics` at commit `a5f4aa4` (one project: hippocampal proteome, ACT vs Sham, McElroy et al.
2020, n = 4 per group). Priority: **scientific validity**.

The audit was **read-only**. Two changes made on the user's request while it ran are not part of it: `07e2e2a` (stop
tracking `CLAUDE.md`) and `43c1519` (fixes of the reproducibility findings; protein, GO and KEGG results unchanged).

## 1. Method

| Agent | Role | Prefix |
|---|---|---|
| code-reviewer | Code and pipeline, rerun of the analysis | COD |
| data-auditor | Data, metadata, composition, acquisition dates | DAT |
| statistics-reviewer | Scientific and statistical review, after the first two | SCI |
| figure-reviewer | Figures and report | VIS |
| reproducibility-checker | Environments, numbers in the texts, conventions | REP |
| Orchestrator | Independent re-run of the main findings, consolidation | AUD |

Checklist: `omics-differential` of [multiagent-audit](https://github.com/arlindomatias/multiagent-audit).

| Severity | Meaning |
|---|---|
| Critical | Invalidates a result or conclusion that is currently published |
| High | Materially distorts results, misleads the reader, or blocks reproduction |
| Medium | Affects robustness or interpretation without reversing conclusions |
| Low, Cosmetic | Maintainability, documentation, form |

## 2. Executive summary

1. **The published enrichment does not support a treatment effect (Critical).** The same pipeline gives 0 to 631 GO
   terms with false group labels; the real labels give 104 and rank 6th of 18. The "higher in ACT" terms follow protein
   mass: small proteins are higher in ACT whatever their function, and two Sham mice differ from each other as much.
   Without the mass trend, OXPHOS, ribosome, G-protein activity and neurodegeneration pathways are not significant.
2. **The 38 "up" and "down" proteins are at chance level (High).** 38 have P < 0.01 and 52 are expected by chance.
3. **The centring of the samples depends on detection depth (High).** A better reference turns 29 up / 9 down into 14 / 15.
4. **"20 of 38 robust" is mostly true by construction (High).** 17 of the 20 have no imputed value to test.
5. **What stands:** no protein passes FDR < 0.05; the data import, the model with the batch term and the arithmetic are
   correct; results are reproducible. "Lower chromatin and DNA binding in ACT" stays only as a hypothesis.
6. **"No protein" does not mean "no effect":** the study detects reliably only changes of about 2.6 log2 units (six-fold).

After merging: **1 Critical, 3 High, 13 Medium**, plus grouped Low and Cosmetic items. Two Medium findings are already fixed.

## 3. Independent verification

`verification/verify.R` is the orchestrator's own code. It uses the project's pinned environment (limma 3.68.5),
`gseGO` as in the pipeline, and a different mass correction (medians of 20 mass bins instead of a loess).
Output: `verification/verify.txt`.

| Finding | Result |
|---|---|
| AUD-01, mass trend | **Reproduced.** Spearman logFC vs mass -0.32 (complete proteins -0.36; -0.28 and -0.31 in the two batches). Alternative tested: abundance does not explain it (partial rho -0.35). Not specific to ACT: Sham_1 vs Sham_2 gives 0.40, and 4 of 18 labelings are as extreme. |
| AUD-01, false labels | **Reproduced.** 0 to 631 GO terms; real 104, rank 6 of 18. The agent's own GO sets gave 0 to 533 and the same rank. |
| AUD-01, after mass correction | **Reproduced, with a nuance.** 57 GO terms remain (13 up, 44 down), 21 of them published; KEGG 0. With complete-protein centring 24 remain. The agents got 25 and 34: the number depends on the method, but the named sets fail in all (OXPHOS 0.83, cytosolic ribosome 1.0, G protein 0.53, inner membrane 0.063). Control: ranking by t without correction keeps 130 terms, so the loss comes from the correction. |
| AUD-01, camera | **Reproduced.** None of the 12 headline sets passes (smallest FDR 0.15). |
| AUD-02, calls | **Reproduced.** 38 against 52 expected; minimum FDR 0.653; false labels 10 to 56 calls, real rank 8 of 18. |
| AUD-03, centring | **Reproduced.** 14 up / 15 down; median logFC 0.118 to -0.042; Alzheimer, Parkinson, ALS and Huntington pathways 0.40 to 0.58. |
| AUD-04, robust count | Two agents found it independently from the published table (17 of 20; 3 of 18). Not re-run. |

The 17 false labelings share samples, and some keep part of the real grouping. They show the level of noise; they are not
an exact test (the smallest possible P is 1/18 = 0.056).

## 4. Consolidated findings

### 4.1 Critical

| ID | Finding | Recommendation | Sources |
|---|---|---|---|
| AUD-01 | The GO/KEGG enrichment is at the level of false labels, and its "higher in ACT" part follows protein mass. Uneven recovery between gel lanes (12 slices per sample) fits best but is not proven; a small real effect on small proteins cannot be excluded. | Withdraw the enrichment claims. Show the mass trend and the false-label result. Use camera or fry as the main set test. | SCI-001, DAT-001, VIS-004 |

### 4.2 High

| ID | Finding | Recommendation | Sources |
|---|---|---|---|
| AUD-02 | The P < 0.01 fallback list holds no more proteins than chance, but the KPIs, volcano, heatmap and tables show it as a result. "Exploratory" appears once. | Remove the fallback; fix AUD-11 first. | SCI-002, VIS-001 |
| AUD-03 | Each sample is centred on the median of its own detected proteins, which rises when weak proteins are missed. | Use the proteins seen in all samples as reference, pairwise ratios as a check. | COD-001, DAT-002, SCI-003 |
| AUD-04 | The "20 / 38 robust without imputation" KPI tests nothing for proteins without missing values. Of the 18 calls with imputed values, 3 hold. | Drop the KPI and the word "robust". | VIS-002, COD-002 |

### 4.3 Medium

| ID | Finding | Status | Sources |
|---|---|---|---|
| AUD-05 | One random imputation is treated as measured data: 29 to 43 calls over 200 seeds. The P values of the fit without imputation are approximate. | Open | COD-003, COD-004, COD-009, DAT-003, SCI-005 |
| AUD-06 | No limitations, power or main-findings section. | Open | SCI-006, VIS-008 |
| AUD-07 | The batch term is justified (runs on 10-14 and 15-19 November 2018), but batch 1 has twice the variance, the two batches' effects barely agree (r = 0.08), and the PCA shows no group separation; the report says none of this. | Open | SCI-007, DAT-004, VIS-007 |
| AUD-08 | Sham was always acquired before ACT, so instrument drift inside a block cannot be separated from treatment. | Open | DAT-005, SCI-008 |
| AUD-09 | "Lower chromatin and DNA binding" is not a mass effect, but has no FDR support, and the RIPA extraction recovers chromatin incompletely. | Open | SCI-004, DAT-008 |
| AUD-10 | The p-value histogram and QQ plot are described in general and never read: there is no peak near zero, and t is shifted towards ACT. | Open | VIS-003 |
| AUD-11 | The heatmap code stops with 0 or 1 called protein. | Open | COD-007 |
| AUD-12 | KEGG, ORA and figures of an earlier run could enter the report. | **Fixed** (`43c1519`); these files are still undeclared, by decision | COD-005, REP-002 |
| AUD-13 | Term counts depend on software version and seed; the seed is not reset before KEGG (12 published, 14 if reset, 11 to 16 over seeds). | Partly fixed: versions, KEGG date and the caveat are in the report; the seed is open | COD-006, REP-003, SCI-009 |
| AUD-14 | 154 old symbols do not map to Entrez (123 to 125 recoverable); 57 tested proteins have no symbol, one of them a call without a name in the figures. | Open; small effect | DAT-007, COD-010 |
| AUD-15 | The raw data are public (PRIDE PXD017271), but the repository said no accession was known. | **Fixed** (`43c1519`) | REP-001, DAT-006 |
| AUD-16 | The volcano names mainly calls that fail without imputation, and half of the panel is empty. | Open | VIS-005 |
| AUD-17 | Down proteins are green in the MD plot; the caption says blue. | Open | VIS-006 |

### 4.4 Low and Cosmetic

| Area | Open items | Sources |
|---|---|---|
| Figures | Enrichment map without direction; unnamed heatmap row; undefined GeneRatio; image alt text is the file name (shared with bulk-rna-seq); density colours; small title and order issues | VIS-009 to VIS-014 |
| Code and data | Number of GO terms tested not saved; wrong ORA background in the text; `prepare.sh` does not validate columns; mass 0 and one invalid length in the input; `dataset` key unread; fixed conclusions in `report.py` | COD-011 to COD-013, DAT-010 |
| Conventions | `env/` instead of `envs/`; old `CLAUDE.md` in the public history | REP-006, REP-012 |

Fixed in `43c1519` or in the local `CLAUDE.md`: REP-004, REP-005, REP-007 to REP-011, COD-008, DAT-009, and the group keys of COD-011.

## 5. Conflicts and severity changes

| Topic | Agents | Resolution |
|---|---|---|
| "20 / 38 robust" | code-reviewer Medium, figure-reviewer High | **High**: a headline number misleads the reader |
| Cause of the enrichment | data-auditor: bias by protein mass; statistics-reviewer: noise between samples, seen as signal by GSEA | Both hold. The mass gradient is the main form of the noise, and it is not specific to ACT |
| Terms left after mass correction | 25, 34, 57 or 24 | Depends on the method and centring. The named sets fail in all; inner membrane is borderline in the statistics-reviewer's variants |
| Reference for centring | code-reviewer: the data cannot show which is right; statistics-reviewer: own median is not defensible | The second: in one sample, detection alone moves the median by up to 0.67 log2 |

## 6. User decisions

| # | Topic | Decision (2026-12-18) | Findings |
|---|---|---|---|
| 1 | Enrichment claims | **Withdraw.** Write the README from scratch, without mentioning the earlier results | AUD-01 |
| 2 | P < 0.01 fallback | **Remove** | AUD-02, 04, 11, 16 |
| 3 | Main analysis | **Complete-protein centring and observed values only** (at least 6 of 8); multiple imputation as sensitivity | AUD-03, 05 |
| 4 | Chromatin | **Keep as a hypothesis** with the extraction caveat | AUD-09 |
| 5 | PRIDE raw data | **No** download or reprocessing | AUD-01 |

Result of decision 3: no protein at FDR < 0.05 in the main model (smallest 0.059, Antkmt). Antkmt passes with quantile
normalization (0.045) and with batch weights (0.009); 2 of 17 false labelings also give one protein. The model was chosen when
its result was already known from this audit, so it must not be described as fixed in advance.

## 7. Missing analyses worth doing

| Rank | Analysis | Why it matters here | Effort |
|---|---|---|---|
| 1 | False-label null for calls and GSEA, with a figure | Shows the reader the noise level | S |
| 2 | logFC vs mass, with a corrected sensitivity analysis | Largest artefact, invisible in the report | S |
| 3 | camera or fry as the main set test | Respects correlation between proteins | S |
| 4 | Detectable effect in a Limitations section | Separates "not found" from "no effect" | S |
| 5 | Batch-level weights as sensitivity | Batch 1 has twice the variance | S |
| 6 | Chromatin sets in the hippocampal RNA-seq, defined beforehand | Independent data for the only hypothesis left | M |
| 7 | Slice-level check in PXD017271 (declined, decision 5) | Only test of the gel explanation | M |

Not worth doing: more enrichment tools, networks or ORA on the 38 proteins; tuning the imputation; SVA or RUV.
Details: `agents/statistics-reviewer/missing_analyses.md`.

## 8. Figures and panels

Proposals per figure and a one-page panel: `agents/figure-reviewer/panels.md`. They depend on decisions 1 to 3.
New figures needed: logFC vs mass, and numbers of terms with real and false labels.

## 9. Remediation plan and progress

| Stage | Content | Findings | Status |
|---|---|---|---|
| 0. Reproducibility | KEGG cache, stale files, pinned versions, sources, personal paths | AUD-12, 13 (part), 15 | Done, `43c1519` |
| 1. Correctness | Heatmap only with two or more proteins, MD colours, mapping by accession, seed set before each GSEA | AUD-11, 13, 14, 17 | Done |
| 2. Analysis rules | Centring, observed-value model, no fallback | AUD-02 to 05 | Done |
| 3. Interpretation | Permuted labels, mass trend, camera, power; README and report rewritten; limitations | AUD-01, 06 to 10 | Done |
| 4. Figures | 10 figures instead of 15; volcano, MD plot, density and P-value figures redrawn | AUD-16, VIS-009 to 011, 013, 014 | Done |
| Open | Image alt text (shared with bulk-rna-seq), validation in `prepare.sh`, `env/` folder name, one-page summary panel | VIS-012, COD-013, REP-006 | Not requested |

Stages 1 to 4 were done on 2026-12-18. Two runs, the second in the pinned environment, gave identical tables. In sections 4.2 and 4.3
"Open" describes the audited commit.

The suggested wording for 18 claims is in `agents/statistics-reviewer/claims.md`.

## 10. Checks that found no problem

- **Input:** `processed.csv` equals the raw iBAQ of Table S1; groups and samples are right; the file is identical to the journal's.
- **Model and arithmetic:** contrast direction, joins and batch term are right; the animal is the unit of analysis.
- **Rerun:** all result tables reproduced, also in the pinned environment.
- **Numbers:** 760 values in README, report and `CLAUDE.md` match the tables; counts in the figures match too.
- **Batch:** supported by depth, variance and acquisition dates.
- **Composition:** plasma, myelin and synapse markers do not differ between groups; no evident sample swap.
- **Secrets:** no known token pattern in any commit.

## 11. Not checked

- Cause of the mass trend (slice-level data), gel layout, dissection purity, choroid plexus and thalamus content (too few markers).
- VSN, proDA and msqrob2 (not installed); peptide-level data.
- 31 of 192 raw-file headers; the run order was not rechecked by a second agent.
- Rendering of the report in a browser.

## 12. Agent files

| Agent | Files in `agents/<agent>/` |
|---|---|
| code-reviewer | `findings.md`, `analysis_logic.md`, `config_map.md`, `checks/` |
| data-auditor | `findings.md`, `profile.md`, `samples_proteomics.tsv`, `checks/` |
| statistics-reviewer | `findings.md`, `claims.md`, `missing_analyses.md`, `checks/` |
| figure-reviewer | `findings.md`, `panels.md`, `checks/` |
| reproducibility-checker | `findings.md`, `report_vs_tables.md`, `checks/` |

The scripts in `checks/` were run on a clone of `a5f4aa4`. In two of them a temporary or personal path was made relative
afterwards. Line numbers in the findings refer to that commit.
