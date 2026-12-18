# Claims in README and report

S = supported, O = overstated, U = unsupported.

| # | Where | Claim | Verdict | Why | Suggested wording |
|---|---|---|---|---|---|
| 1 | README, report | 5,514 protein groups, 5,200 tested | S | Reproduced | Keep |
| 2 | README, report | No protein passes FDR < 0.05 | S | Minimum FDR 0.65; holds in six normalisations. One protein passes without imputation, as in 2 of 17 false splits | "No protein passes FDR < 0.05. With n = 4 per group only changes of about 2.6 log2 units or more would be detected reliably." |
| 3 | README, report KPI | 29 up and 9 down in ACT | U | 38 against 52 expected; false labels give 12 to 62; direction depends on centring | Remove. If kept: "38 proteins have P < 0.01, fewer than the 52 expected by chance." |
| 4 | README, report KPI | 20 of 38 calls hold without imputation ("robust") | O | 17 of the 20 have no imputed value; 3 of 18 imputed calls hold | "3 of the 18 calls with imputed values hold without imputation." |
| 5 | README, report | 104 GO terms and 12 KEGG pathways | O | Count correct, but false labels give 0 to 533 GO terms; camera and fry give 0 | "Preranked GSEA returns many terms, but the same pipeline does so with permuted labels, so they are not interpreted." |
| 6 | README | Enriched in ACT: mitochondrial inner membrane, oxidative phosphorylation | U | OXPHOS is not significant after mass correction (0.07 to 1); inner membrane goes from 3e-7 to between 0.01 and 0.5, depending on the variant | "Small proteins, including OXPHOS subunits, are higher in ACT; this follows a protein-size gradient also present between Sham samples." |
| 7 | README | Enriched in ACT: ribosome / synaptic translation | U | Adjusted P 0.1 to 1 after mass correction, with no stable direction | Remove, or merge with 6 |
| 8 | README | Enriched in ACT: G-protein activity | U | Adjusted P 0.17 to 1 after mass correction | Remove, or merge with 6 |
| 9 | README, report | Enriched in ACT: neurodegeneration pathways | U | Needs the published centring; 0.35 to 1 with other references, 0.2 to 1 after per-sample or logFC mass correction (size-matched permutation alone: 0.049 to 0.5) | Remove |
| 10 | README | Lower in ACT: chromatin organization and binding | O | Not a mass effect, but no set passes camera or fry; extraction is an alternative | "Chromatin and DNA-binding proteins tend to be lower in ACT (hypothesis only; extraction differences are possible)." |
| 11 | Report | GSEA is "where the clearest signal of this dataset is" | U | Same pipeline, false labels: up to 533 terms | Remove |
| 12 | Report | "These calls are exploratory ... about 52 proteins are expected" | O | Correct, but does not say that only 38 were observed | Add "38 were observed, so the list is no larger than expected by chance." |
| 13 | Report | Calls without an estimate are "presence/absence patterns rather than quantitative changes" | O | 4 proteins; only 1 is 4/4 against 0/4, the others have 3/4 in one group. Such patterns are as common in false splits | "... are absent from one group; with n = 4 this is compatible with chance." |
| 14 | Report | Replicates 1-2 and 3-4 form two batches | S | Depth, variance and acquisition dates (data-auditor) agree | Add the dates as the basis, and that batch 1 is twice as variable |
| 15 | Report | "A well-behaved test has ... a peak near zero" | O | No peak here: 108 proteins below P 0.02, 104 expected (figure-reviewer). The text does not say so | Add "There is no peak near zero in this dataset." |
| 16 | Report | No ORA term: "the sets are small compared with the ~5,200-protein background" | O | The list is also at chance level, so ORA has nothing to find | "No term passes; the input list is no larger than expected by chance." |
| 17 | README | "Independent re-analysis" of raw iBAQ | S | Matches code and user decision | Keep |
| 18 | README title, report title | "Chemotherapy-induced changes in the mouse hippocampal proteome" | O | No change was established | "Effect of chemotherapy on the mouse hippocampal proteome: a re-analysis" |
