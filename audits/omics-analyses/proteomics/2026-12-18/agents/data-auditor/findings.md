# data-auditor findings: data and metadata (DAT)

Commit a5f4aa4. Scripts and how to run them: `checks/`. R = `scripts/ACT_mcelroy_limma_ijms730741.R`.

[DAT-001] Agent: data-auditor | Severity: Critical | Confidence: High
Category: data
Projects affected: proteomics
Location: results/gsea_GO.csv, results/gsea_KEGG.csv, results/ACT_vs_Sham_limma_DE.csv; README.md "Current results"; report sections "Gene set enrichment" and "Differentially abundant proteins"
Description: The ACT vs Sham fold changes follow protein size. Small proteins are higher in ACT whatever their function, and the terms published as higher in ACT (OXPHOS, inner membrane, ribosome, G-protein activity) are sets of small proteins. The samples were separated on SDS-PAGE and cut into 12 slices (article, 4.8.2), so uneven recovery by size is the likely cause; the association is certain, the cause is not proven. The published "up in ACT" biology cannot be told apart from this technical axis.
Evidence: checks/05, 06, 10. Spearman logFC vs mass = -0.32 (5,200 proteins), -0.34 in complete proteins without any mitochondrial or ribosomal protein, -0.29 without imputation, and -0.25 and -0.27 in the two pairs separately. All 29 Up calls are <= 36.8 kDa (38% of tested proteins are). Of P < 0.05 proteins under 30 kDa, 185 are up and 6 down; at or above 70 kDa, 11 up and 17 down. All 79 GO and 12 KEGG terms with NES > 0 have a leading-edge median mass below 30 kDa (tested median 47). Ranking proteins by small size alone gives 76 of the 104 published GO terms with the same sign. After removing the mass trend (fitted without mitochondrial and ribosomal proteins), 25 of 104 terms remain; adjusted p: inner membrane 9e-7 to 0.056, OXPHOS 5e-4 to 0.53, cytosolic ribosome 4e-4 to 0.68, G-protein activity 4e-6 to 0.061. Size gradients this strong are common between these samples: 12 of the 36 pair-preserving relabelings give |rho| at least as large (p = 0.33).
Recommendation: Withdraw the "higher in ACT" enrichment claims from the README and report, or present them as not separable from a protein-size bias. Add a logFC vs mass plot and a sensitivity analysis with a per-sample mass correction. Correction can also remove real changes in small proteins, so it is a sensitivity check and not proof of no effect.
Related: DAT-002, DAT-003

[DAT-002] Agent: data-auditor | Severity: High | Confidence: High
Category: method
Projects affected: proteomics
Location: R, "Normalization: median centering" (`sample_medians`, `log_norm`); results/ACT_vs_Sham_limma_DE.csv
Description: Each sample is centred on the median of the proteins it happens to detect. Low-depth samples miss the weak proteins, so their median is too high and centring pushes their values down. The batch term absorbs the part shared by the pair, but a shift towards ACT remains and creates the excess of "up" proteins.
Evidence: checks/05. After centring, the median of the 3,596 proteins seen in all samples should be equal, but is 20.4, 20.3, 20.9, 20.9 (Sham) and 20.5, 20.8, 20.9, 20.9 (ACT): 0.41 lower in replicates 1-2 (p = 0.006) and 0.16 higher in ACT (p = 0.14). Median logFC is +0.12 and P < 0.05 gives 268 up against 48 down. Centring on the complete proteins instead changes the calls from 29 up / 9 down to 14 up / 15 down; 23 are shared.
Recommendation: Compute the sample offset on proteins quantified in all samples (or use a robust pairwise method), then rebuild the results.
Related: DAT-001

[DAT-003] Agent: data-auditor | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R, `impute_minprob`; results/ACT_vs_Sham_limma_DE.csv
Description: Missing values depend strongly on intensity, so a left-censored method is reasonable in kind. But most gaps come from the low depth of replicates 1-2, and the imputed values are far below what the same proteins show in replicates 3-4. This creates large fold changes, above all among the Down calls. The report already discloses `robust_noimp`; seed dependence and the imbalance are not shown.
Evidence: checks/03, 05, 07. Missing share in the lowest intensity decile is 41-73% in replicates 1-2 and 13-20% in 3-4; in the highest decile it is 0-0.2%. Replicates 1-2 hold 2,708 of 3,272 imputed cells; Sham has 1,958 and ACT 1,314. 1,604 of 5,200 tested proteins have an imputed value. The imputed median is 2.6 to 3.0 log2 below the replicate 3-4 mean of the same proteins. 18 of 38 calls contain an imputed value (10 of 29 Up, 8 of 9 Down); 3 of those 18 hold without imputation. Over 50 seeds the number of calls is 31 to 44, and 9 of the 38 are called in fewer than half of the seeds.
Recommendation: Make the no-imputation fit (or a model of detection probability) the main analysis and report imputed results as sensitivity, over several seeds.
Related: DAT-004

[DAT-004] Agent: data-auditor | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R, `metadata$batch` and `design`; Snakefile "Replicate pair as batch"; report "Sample similarity"
Description: The replicate pair as batch is supported, by the data and by the acquisition dates. What it does not solve is precision: replicates 1-2 are much noisier, and the model gives all samples the same weight. After batch correction the PCA is dominated by single low-depth samples, not by group.
Evidence: checks/04, 08. Pair 1-2 | 3-4 has the lowest residual variance of 18 balanced splits (0.58; next 0.68). Runs: replicates 1-2 on 10-14 November 2018, 3-4 on 15-19 November, about 21 h apart. ACT-MnBuOE shows the same depth pattern in replicate 1 (1,115 missing) but not fully in replicate 2 (371). Mean residual variance is 0.79 in replicates 1-2 and 0.38 in 3-4; arrayWeights are 0.50-0.77 and 1.27-2.36. logFC from pair 1 and pair 2 correlate at r = 0.08. With arrayWeights there are 43 calls, 21 shared with the published 38, and still none at FDR < 0.05.
Recommendation: Keep the batch term, document the run dates as its basis, and add `arrayWeights` as a planned sensitivity analysis.
Related: DAT-005

[DAT-005] Agent: data-auditor | Severity: Medium | Confidence: Medium
Category: data
Projects affected: proteomics
Location: study design (PXD017271 raw files); not mentioned in README or report
Description: Samples were acquired in a fixed order, Sham then ACT, in every replicate block. Group is therefore tied to position in the block, and an instrument drift within a block would look like a treatment effect. The pair term cannot remove it. Whether it biased these results is not known.
Evidence: checks/08, checks/acquisition_times.tsv. First slices: 100 on 10 Nov 16:19 and 200 on 11 Nov 04:35; 101 on 12 Nov 17:21 and 201 on 13 Nov 05:36; 102 on 15 Nov 13:49 and 202 on 16 Nov (slice 2 at 03:01); 103 on 17 Nov 14:51 and 203 on 18 Nov 03:06. Missing values do not fall consistently from Sham to ACT (1059/967, 1190/575, 208/215, 276/320).
Recommendation: State it as a design limitation in the report.

[DAT-006] Agent: data-auditor | Severity: Medium | Confidence: High
Category: docs
Projects affected: proteomics
Location: CLAUDE.md:95 ("No PRIDE accession is known"); README.md "Dataset"; script name suffix `ijms730741`
Description: The raw data are public as PXD017271, and the article says so in section 4.8.2. The repository misses the primary source, the run metadata and the option of a new search with LFQ/MaxLFQ, which suits comparisons between samples better than raw iBAQ. CLAUDE.md:84 also asks for the PXD accession in script names when one exists.
Evidence: https://www.ebi.ac.uk/pride/ws/archive/v3/projects/PXD017271 (public 2020-05-27, CC0). The file list has 180 raw files; the 12 of sample 400 are not in it.
Recommendation: Add the accession to README, CLAUDE.md and the report. Consider reprocessing from raw files (about 84 GB) as a separate decision.

[DAT-007] Agent: data-auditor | Severity: Medium | Confidence: High
Category: data
Projects affected: proteomics
Location: R, `SYMBOL = sub(";.*", ...)` and `bitr(... "SYMBOL" ...)`; CLAUDE.md "`Gene names` may hold several symbols separated by `;`"
Description: Mapping by 2019 symbols loses proteins that current names or accessions would recover, including ATP synthase subunits and septins. The column never contains `;`, so the note and the code do not match the data, and groups with several genes are treated as one gene without warning. Duplicate symbols are collapsed to the smallest P, which favours the extreme value.
Evidence: checks/01, 02. 154 of 5,004 symbols fail; 123 have a unique current alias (Atp5c1, Atp5d, Atp5l, Ca2, Phb, Sept7). Another 57 tested proteins have no gene name; 171 of these 211 proteins map by UniProt accession. 280 groups list more than one gene in the FASTA header. 123 mapped symbols cover 262 rows, and 54 of them have fold changes of opposite sign. Two calls are lost from enrichment: Q8WUR0 (C19orf12 homolog, no label in figures) and Q921M7 (Fam49b, now Cyrib). No Excel dates were found.
Recommendation: Map by UniProt accession first and by alias second; flag groups with several genes.

[DAT-008] Agent: data-auditor | Severity: Low | Confidence: Medium
Category: interpretation
Projects affected: proteomics
Location: README.md "Lower in ACT: chromatin organization and binding"
Description: The chromatin signal is not explained by protein size, but the lysate was the supernatant of a mild RIPA extraction after 20,000 g, which recovers chromatin incompletely. A difference in extraction cannot be excluded, and the evidence is weak once correlation between proteins is considered.
Evidence: checks/05, 06. Set shift relative to all proteins -0.21, and -0.16 after the size correction; adjusted p for histone binding 0.008 before and 0.011 after. camera with estimated correlation: P = 0.066, FDR 0.16 to 0.21 over the nine sets tested.
Recommendation: Keep it only as a hypothesis and name the extraction limit.

[DAT-009] Agent: data-auditor | Severity: Low | Confidence: High
Category: docs
Projects affected: proteomics
Location: CLAUDE.md:96 ("after the Morris water maze")
Description: The article says the proteomics mice were a separate small cohort killed one day after the last MnBuOE injection (4.8.1). It does not say they did the water maze. "About four weeks after chemotherapy" is consistent with the schedule.

[DAT-010] Agent: data-auditor | Severity: Low | Confidence: High
Category: data
Projects affected: proteomics
Location: data/processed.csv, `Mol. weight [kDa]`, `Sequence length`
Description: 16 rows have mass 0 (entries deleted from UniProt), 18 have no length, and Q6ZPJ0 (Tex2) has the length "v". These come from the published table and do not affect the current results, but a mass correction must treat 0 as missing.

## Checks that found no problem

- `processed.csv` against Table S1: 5,514 accessions in the same order, no duplicates, all 8 iBAQ columns and the gene, name and header columns identical; 100-103 = Sham_1-4, 200-203 = ACT_1-4 (checks/01).
- Table S1 iBAQ against Tables S2 and S3 for their 19 listed proteins: identical, so annotation and intensities are row-aligned there.
- The pipeline matrix and logFC were reproduced from the CSV (maximum difference 5e-15) (checks/03).
- Values are raw linear iBAQ with 0 as missing; log2 is appropriate; no negative or non-numeric value.
- No sample swap is evident: all pairwise Pearson correlations are 0.91 to 0.96. ACT_1 (0.917) and Sham_2 (0.920) are the weakest samples, not clear errors.
- Blood plasma, myelin, synapse and astrocyte scores do not differ between groups (p 0.54 to 0.87). Haemoglobin is higher in ACT (+0.97, p = 0.07), mostly because Sham_1 is low.
- No reverse hits or contaminant-prefixed accessions; one group has such a tag inside its header.
- Licence: open-access article, PRIDE record CC0.

## Not checked

- Slice-level intensities, which would confirm or reject the gel-recovery explanation of DAT-001: they need the PRIDE result files (4 GB or more).
- 31 of 192 raw headers could not be read, including all of sample 400; its position in the run is inferred.
- MnBuOE (300-303) iBAQ: not in Table S1, only for the few proteins of Tables S2 and S3.
- Gel layout, cage, mouse identity and RNA or protein quality: not reported.
- Dissection purity and choroid plexus or thalamus contamination: 1 to 6 usable markers per set, too few for a conclusion.

## Hand-offs

- code-reviewer: the centring step (DAT-002), the `;` split that never matches and the smallest-P rule for duplicates (DAT-007).
- statistics-reviewer: DAT-001 first. Please repeat the enrichment with a size correction and a correlation-aware or label-permutation test, and judge the batch model with sample weights (DAT-004) and the fixed run order (DAT-005).
- figure-reviewer: volcano, MD plot and GSEA figures show the size and centring bias (29 up, 9 down); a logFC vs mass figure is missing. Q8WUR0 has no label.
- reproducibility-checker: the PRIDE accession (DAT-006) and seed dependence of the calls (DAT-003).
