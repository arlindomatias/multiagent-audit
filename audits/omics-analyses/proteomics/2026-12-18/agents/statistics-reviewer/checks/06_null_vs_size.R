# Link between the size trend of a label split and its number of GSEA terms, and confidence intervals of the size-corrected set scores.
# Run after 03: Rscript 06_null_vs_size.R <clone> <work>. Expected: see 06_null_vs_size.out.txt
source(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "common.R"))
x <- readRDS(file.path(work, "null_pipelineownmedian.rds")); y <- readRDS(file.path(work, "null_ownmediansize.rds"))
n <- t(sapply(x, `[[`, "n")); m <- t(sapply(y, `[[`, "n"))
cat("17 false splits: Spearman of |rho with mass| and GO count:", cor(abs(n[-1, "rho"]), n[-1, "GO.sig"], method = "s"), "\n"); cat("median GO count with |rho| >= 0.2:", median(n[-1, "GO.sig"][abs(n[-1, "rho"]) >= .2]), " with |rho| < 0.2:", median(n[-1, "GO.sig"][abs(n[-1, "rho"]) < .2]), "\n")
cat("false splits with any GO term: pipeline", sum(n[-1, "GO.sig"] > 0), " size-corrected", sum(m[-1, "GO.sig"] > 0), "of 17; with >= 104:", sum(n[-1, "GO.sig"] >= 104), "; with >= 38 calls:", sum(n[-1, "up"] + n[-1, "down"] >= 38), "\n")
M <- size_loess(norm_cp(F0)); O <- norm_cp(F0)
for (h in names(HL)) { f <- function(Z) { i <- intersect(HLidx[[h]], which(CP)); v <- colMeans(Z[i, ]) - colMeans(Z[setdiff(which(CP), i), ]); l <- lm(v ~ grp + bat); c(coef(l)[2], confint(l)[2, ]) }; cat(sprintf("%-22s uncorrected %.2f [%.2f, %.2f]   size-corrected %.2f [%.2f, %.2f]\n", h, f(O)[1], f(O)[2], f(O)[3], f(M)[1], f(M)[2], f(M)[3])) }
