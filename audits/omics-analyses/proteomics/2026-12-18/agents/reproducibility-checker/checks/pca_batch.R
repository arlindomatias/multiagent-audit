# PCA variance with and without batch correction, same seed and steps as the pipeline script.
# Run from the repository root:  Rscript audit/2026-12-18/agents/reproducibility-checker/checks/pca_batch.R
# Needs limma. Prints only, writes nothing.
# Expected at a5f4aa4: corrected 27.4 22.4 20.7 12.0 (the published values); uncorrected PC1 separates most
# B1 from B2 samples.
suppressPackageStartupMessages(library(limma))
set.seed(42)
raw <- read.csv("data/processed.csv", check.names = FALSE)
s <- grep("^(Sham|ACT)_", names(raw), value = TRUE)
m <- as.matrix(raw[, s]); m[m == 0] <- NA; m <- log2(m)
g <- factor(sub("_.*", "", s), levels = c("Sham", "ACT")); b <- factor(ifelse(as.integer(sub(".*_", "", s)) <= 2, "B1", "B2"))
m <- m[pmax(rowSums(!is.na(m[, g == "Sham"])), rowSums(!is.na(m[, g == "ACT"]))) >= 3, ]
md <- apply(m, 2, median, na.rm = TRUE); m <- sweep(m, 2, md - median(md))
for (j in seq_len(ncol(m))) { k <- is.na(m[, j]); mu <- mean(m[, j], na.rm = TRUE); sd1 <- sd(m[, j], na.rm = TRUE)
  m[k, j] <- rnorm(sum(k), mu - 1.8 * sd1, 0.3 * sd1) }
v <- function(x) round(100 * x$sdev^2 / sum(x$sdev^2), 1)[1:4]
p0 <- prcomp(t(m)); p1 <- prcomp(t(removeBatchEffect(m, batch = b, design = model.matrix(~ g))))
cat("proteins", nrow(m), "\ncorrected  ", v(p1), "\nuncorrected", v(p0), "\nuncorrected PC1:\n"); print(round(p0$x[, 1], 1))
cat("share of PC1 variance explained by batch:", round(summary(lm(p0$x[, 1] ~ b))$r.squared, 2), " by group:", round(summary(lm(p0$x[, 1] ~ g))$r.squared, 2), "\n")
