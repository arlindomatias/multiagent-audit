# Run from brca_tumor_normal_classification/ with the R env `ml` (needs ReactomePA). Read-only.
# .snakemake/conda/282c9a6a*_/bin/Rscript <path>/sci_enrichment.R
# Expected: up genes alone give 56 pathways, mostly cell cycle; the 65 down genes give 0.
suppressPackageStartupMessages(library(ReactomePA))
top <- read.delim("results/feature_selection/top_genes_full_cohort.tsv", colClasses = c(entrez = "character"))
u <- read.csv("data/features.csv", colClasses = "character")$entrez; u <- unique(u[!is.na(u) & u != ""])
for (d in c("up", "down")) {
  g <- top$entrez[if (d == "up") top$log2_fold_change > 0 else top$log2_fold_change < 0]
  r <- as.data.frame(enrichPathway(g[!is.na(g) & g != ""], universe = u, pvalueCutoff = 0.05, readable = TRUE))
  cat(d, "genes", length(g), "pathways", nrow(r), "\n"); print(head(r$Description, 25))
}
