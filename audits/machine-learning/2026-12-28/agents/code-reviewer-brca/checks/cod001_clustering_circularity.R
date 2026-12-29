# Run from: $HOME/github/machine-learning/brca_tumor_normal_classification (read-only)
# Command: .snakemake/conda/282c9a6a1f3bedc256866a83f7daf819_/bin/Rscript <this file>
# Expected: kmeans/pam agreement 0.959/0.969 with BSS/WSS genes, 0.757/0.748 with top-variance genes
suppressPackageStartupMessages({library(data.table);library(cluster)})
B <- "."
X <- readRDS(file.path(B,"data/expression.rds")); y <- fread(file.path(B,"data/samples.csv"))$class
top <- fread(file.path(B,"results/feature_selection/top_genes_full_cohort.tsv"))
v <- apply(X,2,var); for (nm in c("bss_wss_uses_labels","top_variance_no_labels")) {
 g <- if (nm=="bss_wss_uses_labels") top$feature_id else names(sort(v,decreasing=TRUE))[1:100]
 Z <- scale(X[,g]); set.seed(33); for (m in c("kmeans","pam")) { cl <- if (m=="kmeans") kmeans(Z,2,nstart=20)$cluster else pam(Z,2,cluster.only=TRUE)
  t <- table(cl,y); cat(nm, m, "agreement", round(max(sum(diag(t)), sum(t)-sum(diag(t)))/sum(t),3), "\n") } }
