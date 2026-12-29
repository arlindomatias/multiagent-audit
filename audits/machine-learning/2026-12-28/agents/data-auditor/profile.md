# Data profiles

## brca_tumor_normal_classification
- Source: Broad GDAC Firehose level-3 (TCGA-BRCA). RSEM normalized expression, transformed with log2(x+1).
- Matrix: 1212 samples x 20531 genes, range 0 to 20.98, no missing or non-finite values.
- Samples: 1100 Tumor (1093 code 01, 7 code 06) and 112 Normal (code 11). 1093 patients.
- Patients: 981 tumor only, 112 tumor and normal, 0 normal only. 7 have primary and metastasis.
- Split: train 849 (771 T, 78 N; 765 patients), test 363 (329 T, 34 N; 328 patients). No patient overlap.
- Features: 278 constant overall, 303 constant in training. "all genes" models use 20228.
- QC: no identical rows; no pair with r > 0.99. Lowest median correlation 0.44 (TCGA-GI-A2C8-11A).
- Covariates: plate and tissue source site, see DAT-002.
- Copy number: 2199 samples, 1098 patients. Normals: 979 blood (10), 133 solid tissue (11).

## multiclass_cancer_classification
- Source: UCI dataset 401. Matrix 801 x 20531, range 0 to 20.78, 14.2% zeros, no missing values.
- Classes: BRCA 300, KIRC 146, LUAD 141, PRAD 136, COAD 78.
- Split (BRCA/COAD/KIRC/LUAD/PRAD): train 560 (210/54/102/99/95), validation 120 (45/12/22/21/20), test 121 (45/12/22/21/21).
- 267 all-zero columns. No identical rows. Highest between-sample r 0.985, none above 0.99.
- Covariates: none available (no patient, batch, site, sex or age). Patient independence cannot be checked.

## BBB_permeability
Not profiled. See "Not checked" in findings.md.
