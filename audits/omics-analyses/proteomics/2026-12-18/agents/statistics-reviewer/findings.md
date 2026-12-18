# statistics-reviewer findings: science and statistics (SCI)

Commit a5f4aa4. Scripts and their saved outputs (`*.out.txt`) are in `checks/`. Run as `Rscript checks/<x>.R <clone> <work folder>`; 06 needs 03 first.
R = `scripts/ACT_mcelroy_limma_ijms730741.R`. "False splits" = the 17 ways to relabel the 8 samples with 2 + 2 in each batch. "Mass correction" = a loess of log10 mass removed from each sample. Set scores are the mean of a set minus the mean of the other proteins, one value per animal.

**Verdict on DAT-001: confirmed, with a nuance.** The mass trend is real and it produces the "higher in ACT" enrichment. It is not specific to ACT: samples of the same group differ as much. It is better described as a difference between gel lanes that GSEA reads as signal than as a systematic bias of the ACT group.

[SCI-001] Agent: statistics-reviewer | Severity: Critical | Confidence: High
Category: method
Projects affected: proteomics
Location: results/gsea_GO.csv, results/gsea_KEGG.csv; README "Current results"; report KPI "104 / 12", section "Gene set enrichment (GSEA)"; R:323-361
Description: The published enrichment is not distinguishable from what the same pipeline gives with false labels, and its "higher in ACT" part follows protein mass. Preranked GSEA treats proteins as independent replicates, so any sample-level gradient shared by many proteins becomes dozens of "significant" terms. The cause of the gradient is not proven. Uneven recovery or slicing between SDS-PAGE lanes fits best, because unrelated protein classes share the same curve in each sample. A real treatment effect on small proteins cannot be excluded.
Evidence:
- False labels (`03`): the pipeline gives 0 to 533 GO terms (real 104; 5 of 17 false splits reach 104; rank p = 6/18 = 0.33). KEGG: 0 to 35 (real 14 with a fresh seed). False splits with |rho with mass| >= 0.2 have a median of 114 GO terms, those below 0.2 a median of 0 (`06`).
- Size trend (`01`): rho = -0.36 in complete proteins, -0.28 in batch 1 and -0.31 in batch 2, -0.32 without mitochondrial and ribosomal proteins, -0.26 to -0.38 inside every compartment tested. It is not intensity (mass coefficient -0.149 alone, -0.162 with intensity and compartment in the model) and not imputation (-0.29 without it). Sequence length is the same variable (rho 0.997 with mass).
- Not specific to ACT (`01`): per-sample slopes are 0.68, -0.54, 0.13, 0.60 in Sham and -0.74, -0.22, 0.42, -0.31 in ACT; group difference p = 0.28 with animals as replicates. Sham_1 against Sham_2 gives rho 0.40. 5 of the 17 false splits are at least as extreme as the real one (rank p = 6/18).
- Curves fitted on mitochondrial/ribosomal proteins and on all others correlate at 0.85 to 0.99 in each sample (`02`).
- After mass correction (`02`): GO terms fall from 104 to 34 (4 up, 30 down), 10 of them published; KEGG from 12 published to 1, none of them published. Six variants (loess with two curve definitions, residual of logFC, four normalisations) agree. OXPHOS, ribosome, synaptic translation, G-protein activity and the neurodegeneration pathways are not significant in any of them (adjusted P 0.10 to 1). Size-matched permutation is less strict: 93 GO sets pass, against 258 with unmatched random sets, and the sets named here have adjusted P 0.07 to 0.8, except Alzheimer disease (0.049). Inner membrane is the borderline case: 0.01 to 0.04 in three variants, 0.24 to 0.49 in the others.
- Tests that respect correlation between proteins, without any mass correction (`03`): camera with estimated correlation and fry give 0 of 4,721 GO sets at FDR 0.05. camera with its default fixed correlation (0.01) gives 39, but up to 244 in false splits.
Recommendation: Withdraw the enrichment claims from README and report. If GSEA stays, show it as exploratory next to the relabelling result and the mass-corrected version, and use camera or fry as the main test.
Related: DAT-001, COD-001, VIS-004

[SCI-002] Agent: statistics-reviewer | Severity: High | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: R:187-198; results/ACT_vs_Sham_limma_DE.csv; report KPI, Figures 4 to 6 and protein tables; README "29 up and 9 down"
Description: The fallback list (P < 0.01, |log2FC| > 0.5) holds no more proteins than chance and no more than false labels. It cannot support a statement about any protein, a count, a direction ("29 up, 9 down") or an ORA. The 29/9 split comes from the centring (SCI-003).
Evidence: `04`: 38 proteins below P 0.01 against 52 expected; among complete proteins 20 against 36. `03`: false splits give 12 to 62 calls, median 28; 7 of 17 reach 38. Only 17 of 38 calls stay in six normalisations, and 3 (Fam151b, Cdh8, Vamp1) stay in every specification and in >= 95% of 200 imputation seeds. Surviving many specifications of the same 8 samples is not replication.
Recommendation: Remove the fallback, as was done in bulk-rna-seq. Report "no protein at FDR < 0.05" and, if wanted, the top proteins by P as a ranked table without calls. COD-007 must be fixed first, because the heatmap stops with fewer than two calls.
Related: VIS-001, COD-003, COD-007

[SCI-003] Agent: statistics-reviewer | Severity: High | Confidence: High
Category: method
Projects affected: proteomics
Location: R:111-112
Description: The median of each sample's own detected proteins is not a defensible reference here, because it rises when weak proteins are missed. The reference should be the same proteins in every sample: the median of the complete proteins, or the median of pairwise ratios over co-detected proteins. Neither removes the mass trend. The neurodegeneration pathways exist only under the published centring.
Evidence: `04`: in one deep sample (Sham_3), keeping only the proteins that Sham_1, Sham_2, ACT_1 or ACT_2 detected moves the median by +0.54, +0.67, +0.52 and +0.21, with no change in abundance. Complete-protein and pairwise references agree (they move logFC by -0.16 and -0.11). Calls: own 29 up / 9 down, complete 14/15, pairwise 17/13, quantile 23/7, cyclic loess 15/11, total sum 11/15. Minimum FDR is 0.50 to 0.65 in all. `02`: Alzheimer, Parkinson, ALS, Huntington and prion pathways have adjusted P 0.01 to 0.05 with own-median centring and 0.4 to 1 with complete, quantile or cyclic loess. VSN was not run (not installed).
Recommendation: Use the median of complete proteins as the main reference and the pairwise one as a check.
Related: COD-001, DAT-002

[SCI-004] Agent: statistics-reviewer | Severity: Medium | Confidence: Medium
Category: interpretation
Projects affected: proteomics
Location: README "Lower in ACT: chromatin organization and binding"; report GO table
Description: Lower chromatin and DNA-binding proteins is the only published direction that is not explained by mass. It is weak and is not a result at FDR level. The extract was a RIPA supernatant, which recovers chromatin incompletely, so extraction is an alternative explanation.
Evidence: After mass correction the real labels give 34 GO terms against 0 to 15 in false splits: rank 1 of 18, p = 0.056, the smallest possible value. Sample score of chromatin organization on complete proteins -0.17 log2 [95% CI -0.29, -0.04], p = 0.018, same sign in both batches and in all leave-one-out fits (`05`, `06`). Against it: no set passes camera or fry at FDR 0.05; 203 of 3,995 sets have sample-score P < 0.05 against about 200 expected and 85 to 249 in false splits; with complete proteins only, chromatin binding (0.23) and chromatin organization (0.16) lose GSEA significance, while DNA binding (0.002) keeps it. These sets were also picked after seeing the data.
Recommendation: Keep it only as a hypothesis, with the extraction caveat.
Related: DAT-008

[SCI-005] Agent: statistics-reviewer | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R:116-125, 200-214; report "Sensitivity to imputation"; README "20 of these 38 calls hold"
Description: One MinProb draw treated as measured data is not acceptable as the main analysis: it ignores imputation uncertainty. "Robust" should mean that a call does not depend on the draw, the reference or the model, and it is meaningful only for calls that contain imputed values. Dropping imputation does not create a discovery either.
Evidence: `04`: 200 seeds give 29 to 43 calls; 4 of the 18 calls with imputed values appear in >= 95% of seeds. Pooling 50 imputations by Rubin's rules leaves 15 calls (13 up, 2 down), 3 of them with imputed values, minimum FDR 0.96. Without imputation, one protein (Antkmt) has FDR 0.029, but 0.067 with complete-protein centring, and 2 of 17 false splits also give one protein at FDR < 0.05 (`05`). The fit recommended below (`07`) gives minimum FDR 0.059 (Antkmt), and 0.009 with batch-level weights, where 3 of 17 false splits also have a protein at FDR < 0.05. One such protein is therefore at chance level. A detection test cannot help at n = 4: 4/4 against 0/4 has Fisher P = 0.029, and only 2 proteins show that pattern (0 to 6 in false splits).
Recommendation: Make limma on observed values (complete-protein centring, proteins with at least 6 of 8 values, design `~ group + batch`) the main analysis, decided before looking at the calls, with multiple imputation as sensitivity. Remove the word "robust" and the 20 / 38 KPI.
Related: COD-002, COD-003, COD-004, COD-009, DAT-003, VIS-002

[SCI-006] Agent: statistics-reviewer | Severity: Medium | Confidence: High
Category: interpretation
Projects affected: proteomics
Location: README and report (no statement on power or limitations)
Description: The study can detect only very large changes. "No protein passes FDR" must not be read as "no effect", and the report does not say so.
Evidence: `04`, 80% power, 4 + 4, observed variance. For a complete protein of median variability (SD 0.61) the detectable |log2FC| is 1.8 at P < 0.01, 2.6 at FDR 5% if 100 proteins truly change, and 3.4 if 10 do. With missing values it is 3.7, 5.3 and 7.0. About 16 animals per group are needed for |log2FC| 1, and 56 for 0.5.
Recommendation: Add these numbers to a Limitations section.
Related: VIS-008

[SCI-007] Agent: statistics-reviewer | Severity: Medium | Confidence: High
Category: method
Projects affected: proteomics
Location: R:174-179
Description: The model fits the design. The animal is the unit, the batch term is justified, and `trend = TRUE` is reasonable. Two limits are not stated: batch 1 is about twice as variable as batch 2, and the effects of the two batches do not agree.
Evidence: `04`: residual variance in complete proteins 0.49 (B1) against 0.24 (B2). Residual df 5 plus prior df 4.6. Calls: no batch term 20, trend FALSE 38, robust eBayes 35, array weights 43, weights by batch 45; minimum FDR 0.24 to 0.84, so no choice changes the conclusion. logFC of the two batches correlates at 0.08 (Spearman 0.17), and at -0.01 after mass correction; false splits give -0.20 to 0.20.
Recommendation: Keep the model, add batch-level weights as a sensitivity analysis, and report the lack of agreement between batches.
Related: DAT-004

[SCI-008] Agent: statistics-reviewer | Severity: Medium | Confidence: Medium
Category: data
Projects affected: proteomics
Location: study design; not mentioned in README or report
Description: Sham was acquired before ACT in all four blocks (DAT-005), so drift inside a block cannot be separated from treatment by any model. No sign of a steady drift was found, but four blocks cannot exclude it.
Evidence: Acquisition order from data-auditor (`data-auditor/checks/acquisition_times.tsv`), not rechecked. The mass slope does not move steadily along the order Sham, ACT, ACT-MnBuOE (means 0.16, -0.27, 0.11; `01`).
Recommendation: State it as a limitation.
Related: DAT-005

[SCI-009] Agent: statistics-reviewer | Severity: Low | Confidence: High
Category: reproducibility
Location: R:358-360
Description: The seed dependence of the KEGG count is only Monte Carlo noise: 11 to 16 pathways over 20 seeds with `nPermSimple` 1000, and 12 in all of 5 seeds with 1e5 (`05`). Raise `nPermSimple` if GSEA stays. This does not matter next to SCI-001.

## Checks that found no problem
- My refit reproduces the published logFC (maximum difference 2e-14), the 29/9 calls, the 104 GO terms and the 12 KEGG pathways.
- Unit of analysis: one animal per sample, no pseudoreplication in the protein-level model.
- The main conclusion "no protein at FDR < 0.05" holds in all six normalisations and in all model variants fitted on the 8 samples with imputation.
- Synaptic proteins: no group difference was reported by data-auditor, and nothing here contradicts it.

## What can and cannot be said about the cause of the mass trend
- Can: it is a property of individual samples, shared by unrelated proteins, and as large between two Sham animals as between groups.
- Cannot: that slicing or gel recovery is the cause (slice-level data needed), that ACT has no effect on small proteins, or that mass correction gives the true biology. After correction the 95% CI for OXPHOS is -0.15 to +0.22 log2 (`06`), so a small change stays possible.

## Not checked
- How little the null resolves: 18 splits, smallest p 0.056. Eight of the 17 false splits keep part of the real effect, and the splits share samples, so they are a guide and not an exact test.
- VSN, proDA and msqrob2 (not installed); slice-level and peptide-level data (PRIDE, large downloads).
- The scripts were run on the repository commit with limma 3.66.0, not in the pinned environment.

## Hand-offs
- code-reviewer: COD-007 must be fixed before the fallback is removed.
- data-auditor: slice-level MaxQuant output in PXD017271 would settle the gel explanation.
- figure-reviewer: figures needed are logFC against mass, and GSEA counts for real and false labels.
- reproducibility-checker: none.
