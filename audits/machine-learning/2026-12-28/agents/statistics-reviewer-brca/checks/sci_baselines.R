# Run from brca_tumor_normal_classification/ with the R env `ml`. Read-only, prints to stdout.
# .snakemake/conda/282c9a6a*_/bin/Rscript <path>/sci_baselines.R
# Expected: top training gene with a threshold set on training data reaches BA near the models;
# many genes do; thousands of genes differ between classes.
x <- readRDS("data/expression.rds"); s <- read.csv("data/train_test_split.csv")
x <- x[s$sample_id, ]; tr <- s$set == "train"; y <- s$class == "Tumor"
ba <- function(p, y) c(sens = mean(p[y]), spec = mean(!p[!y]), BA = (mean(p[y]) + mean(!p[!y])) / 2)
# one gene, one threshold: direction and cut chosen for best training balanced accuracy
stump <- function(v, tr, y) {
  o <- order(v[tr]); vv <- v[tr][o]; yy <- y[tr][o]
  b <- (cumsum(!yy) / sum(!yy) + 1 - cumsum(yy) / sum(yy)) / 2      # call Tumor above cut
  ok <- c(diff(vv) > 0, FALSE); b2 <- ifelse(ok, pmax(b, 1 - b), -1); i <- which.max(b2)
  cut <- (vv[i] + vv[i + 1]) / 2; up <- b[i] >= 0.5
  list(pred = if (up) v > cut else v <= cut, train = b2[i])
}
cat("majority class (test):", ba(rep(TRUE, sum(!tr)), y[!tr]), "\n")
rk <- read.delim("results/classification/bss_wss_ranking_train.tsv")
res <- t(sapply(rk$feature_id, function(g) { m <- stump(x[, g], tr, y); c(train = unname(m$train), ba(m$pred[!tr], y[!tr])) }))
for (i in 1:5) cat("train BSS/WSS rank", i, rk$symbol[i], "test", res[i, -1], "\n")
b <- which.max(res[, "train"]); cat("best gene by TRAINING BA:", rk$symbol[b], "train", res[b, 1], "test", res[b, -1], "\n")
cat("genes with test BA > 0.95:", sum(res[, "BA"] > 0.95), " > 0.90:", sum(res[, "BA"] > 0.90), "of", nrow(res), "\n")
# differential genes, full cohort, Welch t, BH
a <- x[y, ]; n <- x[!y, ]
m1 <- colMeans(a); m0 <- colMeans(n); v1 <- colSums(sweep(a, 2, m1)^2) / (nrow(a) - 1); v0 <- colSums(sweep(n, 2, m0)^2) / (nrow(n) - 1)
se <- sqrt(v1 / nrow(a) + v0 / nrow(n)); df <- se^4 / ((v1 / nrow(a))^2 / (nrow(a) - 1) + (v0 / nrow(n))^2 / (nrow(n) - 1))
p <- p.adjust(2 * pt(-abs((m1 - m0) / se), df), "BH")
cat("genes BH<0.05:", sum(p < .05, na.rm = TRUE), " and |log2FC|>1:", sum(p < .05 & abs(m1 - m0) > 1, na.rm = TRUE), "\n")
# composition: marker scores, Normal vs Tumor
f <- read.csv("data/features.csv")
sets <- list(adipose = c("ADIPOQ", "FABP4", "PLIN1", "LPL", "CIDEC"), proliferation = c("MKI67", "TOP2A", "CCNB1", "CDK1", "AURKB"),
             immune = c("PTPRC", "CD3E", "CD19", "LYZ"), stroma = c("COL1A1", "DCN", "FAP", "COL3A1"))
for (nm in names(sets)) {
  j <- match(sets[[nm]], f$symbol); v <- rowMeans(scale(x[, f$feature_id[j]]))
  auc <- (mean(rank(v)[y]) - (sum(y) + 1) / 2) / sum(!y)
  m <- stump(v, tr, y)
  cat(nm, "score: AUC(Tumor higher)", round(auc, 3), "one-threshold test", round(ba(m$pred[!tr], y[!tr]), 3), "\n")
}
