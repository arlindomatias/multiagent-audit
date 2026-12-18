# data-auditor data profile: proteomics (ijms-730741 / PXD017271), commit a5f4aa4

## Source and design

| Item | Value |
|---|---|
| Article | McElroy et al. 2020, IJMS 21(5):1867, doi:10.3390/ijms21051867, PMC7084440 |
| Public raw data | **PRIDE PXD017271** (stated in section 4.8.2; CC0; 16 samples x 12 gel slices). The repository says none is known (DAT-006) |
| Organism, tissue | Female C57Bl6/J mice, hippocampus; treatment started at 16 weeks of age |
| Timing | AC weekly x4, paclitaxel weekly x4, then 4 weeks of MnBuOE injections. The proteomics mice were killed **one day after the last injection, as a separate small cohort** (4.8.1), so about 4 weeks after chemotherapy and not stated to have done the water maze |
| Extraction | RIPA (1% Triton, 0.1% SDS, 140 mM NaCl), 20,000 g, **supernatant only**: chromatin and other insoluble material is recovered incompletely |
| Fractionation | **SDS-PAGE, each lane cut into 12 slices**, in-gel trypsin, 30 min gradient per slice, Orbitrap Fusion DDA, MaxQuant 1.6.5.0 |
| Pooling, gel layout, randomisation | No pooling, batch, gel layout or randomisation is reported. Gel has 18 wells, 16 samples |
| Groups used | Sham 100-103, ACT 200-203, n = 4 each, one animal per sample as far as stated |
| Excluded on purpose | MnBuOE 300-303 (not in Table S1), ACT-MnBuOE 400-403 (in Table S1, read here for QC only) |

## Matrix

| Item | Value |
|---|---|
| `data/processed.csv` | 5,514 protein groups x 8 samples; raw linear iBAQ, 0 = not quantified; identical to Table S1 |
| Tested | 5,200 (>= 3 of 4 in one group); 3,596 complete in the 8 samples |
| Imputed cells in tested proteins | 3,272 of 41,600 (7.9%): Sham 1,958, ACT 1,314; replicates 1-2 2,708, replicates 3-4 564 |
| Tested proteins with an imputed value | 1,604 (30.8%): 1,351 have one in Sham, 1,056 in ACT |
| Calls with an imputed value | 18 of 38: 10 of 29 Up, 8 of 9 Down |
| iBAQ | Not normalised between samples and no LFQ ratio extraction. log2 + centring + limma is acceptable only if the sample-level bias is removed; median centring alone does not do it (DAT-001, DAT-002) |

## Samples

Full table: `samples_proteomics.tsv`.

| Sample | Missing | Sum iBAQ (1e9) | Median of complete proteins after pipeline centring | Residual variance (complete) | MW slope | arrayWeight |
|---|---|---|---|---|---|---|
| Sham_1 | 1059 | 36.8 | 20.4 | 0.69 | 0.68 | 0.77 |
| Sham_2 | 1190 | 43.2 | 20.3 | 0.80 | -0.54 | 0.53 |
| Sham_3 | 208 | 118.7 | 20.9 | 0.34 | 0.13 | 1.84 |
| Sham_4 | 276 | 114.2 | 20.9 | 0.34 | 0.60 | 2.36 |
| ACT_1 | 967 | 66.4 | 20.5 | 0.91 | -0.74 | 0.50 |
| ACT_2 | 575 | 60.8 | 20.8 | 0.75 | -0.22 | 0.65 |
| ACT_3 | 215 | 117.8 | 20.9 | 0.42 | 0.42 | 1.27 |
| ACT_4 | 320 | 114.0 | 20.9 | 0.42 | -0.31 | 1.37 |
| ACTMn_1 (QC) | 1115 | 41.7 | | | | |
| ACTMn_2 (QC) | 371 | 81.2 | | | | |
| ACTMn_3 (QC) | 234 | 109.2 | | | | |
| ACTMn_4 (QC) | 276 | 108.5 | | | | |

MW slope = change of log2 deviation per 10-fold protein mass, complete proteins.

## Batch

- Raw file headers (161 of 192 read; none of sample 400) show acquisition one sample at a time, 12 slices each, in
  the order 100, 200, 300, (400), 101, 201, 301, 401, 102, ..., 403, from 10 to 19 November 2018.
- Replicates 1-2 ran on 10-14 November and 3-4 on 15-19 November, with a break of about 21 h between sample 401 and
  sample 102, against about 2 h between the other replicate blocks. This is independent support for the pair as batch.
- The pair is also the best of the 18 balanced 2+2 splits (residual variance 0.58 against 0.68 for the next one and
  0.75 without batch; 27 proteins with FDR < 0.05 for batch, 0 or 1 for the others).
- It is not a clean step: ACT_2 and ACTMn_2 are intermediate. The batch term fixes the mean, not the 2.1-fold larger
  residual variance of replicates 1-2 (DAT-004).
- Inside every replicate block Sham ran before ACT, never the reverse (DAT-005).

## Composition

Median deviation of marker proteins, `~ group + pair`, complete proteins. Global median shift of ACT is +0.11, so
subtract it from the group differences.

| Set | n | ACT - Sham | p | Reading |
|---|---|---|---|---|
| OXPHOS subunits | 83 | +0.32 | 0.03 | median mass 17.6 kDa; gone after MW correction (+0.08 over global) |
| Mitochondrial inner membrane | 274 | +0.25 | 0.02 | 31.5 kDa; +0.06 after MW correction |
| Mitochondrial matrix | 192 | +0.16 | 0.12 | larger proteins, close to the global shift |
| Cytosolic ribosomal proteins | 69 | +0.33 | 0.02 | 17.6 kDa; -0.02 after MW correction |
| Chromatin | 110 | -0.15 | 0.25 | 52 kDa; -0.16 after MW correction, so not explained by mass |
| Synapse | 1065 | +0.09 | 0.54 | no difference |
| Myelin | 12 | -0.07 | 0.76 | no difference (ACT_1 low, -0.75) |
| Haemoglobin | 2 | +0.97 | 0.07 | Sham_1 is low; residual blood, no perfusion reported |
| Plasma | 11 | +0.03 | 0.87 | no difference |
| Astrocyte / microglia | 9 / 4 | -0.05 / +0.43 | 0.79 / 0.31 | few markers |
| Thalamus-like | 5 | +0.32 | 0.21 | few markers; Vamp1 +1.84 is one of the calls |
| Cortex/striatum | 2 | +0.63 | 0.34 | ACT_1 alone is high (+1.97) |
| Hippocampus | 6 | +0.31 | 0.32 | no clear difference |
| Choroid plexus (Ttr) | 1 | -0.24 | 0.76 | Sham_1 high (+1.9) |
| Keratin, histones | 1 / 4 | +0.03 / +0.21 | 0.94 / 0.65 | too few to judge; contaminants were removed from Table S1 |

PC1 before batch correction (34.0%) is depth (r with missing count -0.99). After correction PC1 to PC3
(27.4, 22.4, 20.7%) are driven by single low-depth samples (ACT_1, Sham_2, then Sham_1 against ACT_2).
PC1 then follows ribosome (r 0.65), thalamus (0.68) and myelin (-0.88) scores; PC2 follows synapse (0.94).
With n = 8 these correlations are descriptive.
