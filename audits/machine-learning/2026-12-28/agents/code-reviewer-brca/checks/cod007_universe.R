# Run from: $HOME/github/machine-learning/brca_tumor_normal_classification (read-only)
# Command: .snakemake/conda/282c9a6a1f3bedc256866a83f7daf819_/bin/Rscript <this file>
# Expected: pathways 23 (universe 20531), 23 (20253, non-zero), 13 (18634, detected in >=20% of samples)
suppressPackageStartupMessages({library(data.table);library(ReactomePA)})
B <- "."
X <- readRDS(file.path(B,"data/expression.rds")); f <- fread(file.path(B,"data/features.csv"),colClasses="character"); top <- fread(file.path(B,"results/feature_selection/top_genes_full_cohort.tsv"),colClasses=list(character="entrez"))
for (u in list(all=f$entrez, nonzero=f$entrez[colSums(X!=0)>0], det20=f$entrez[colMeans(X>0)>=0.2])) {
 r <- as.data.frame(enrichPathway(top$entrez, universe=u, organism="human", pvalueCutoff=0.05, readable=TRUE)); cat("universe", length(u), "pathways", nrow(r), "BgRatio", r$BgRatio[1], "\n") }
s <- unique(f$symbol[duplicated(f$symbol)]); print(f[symbol %in% s])
