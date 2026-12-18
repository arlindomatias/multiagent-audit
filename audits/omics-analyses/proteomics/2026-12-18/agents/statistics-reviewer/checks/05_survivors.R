# Follow-up of what survives 02 and 03: leave-one-out, complete proteins, weights, false-positive level of the no-imputation fit, KEGG seed, run order.
# Run: Rscript 05_survivors.R <clone> <work>  (about 1 min, 1 thread). Expected: see 05_survivors.out.txt
source(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "common.R"))
K <- c("inner_membrane", "chromatin_binding", "histone_binding", "chromatin_org", "DNA_binding", "ribosome_struct", "OXPHOS_GO")
C <- norm_cp(F0); Zs <- size_loess(C); sc <- function(M, h, use = CP) { x <- intersect(HLidx[[h]], which(use)); y <- setdiff(which(use), x); colMeans(M[x, ], na.rm = TRUE) - colMeans(M[y, ], na.rm = TRUE) }
for (nm in c("complete centring", "complete centring + size")) { M <- if (nm == "complete centring") C else Zs; cat("\n==", nm, ": sample scores on complete proteins, effect, P, leave-one-out range\n")
  for (h in K) { v <- sc(M, h); s <- summary(lm(v ~ grp + bat))$coef[2, ]; lo <- sapply(1:8, function(j) coef(lm(v ~ grp + bat, subset = -j))[2]); d <- c(mean(v[5:6]) - mean(v[1:2]), mean(v[7:8]) - mean(v[3:4]))
    cat(sprintf("%-18s n %3d  %s | ACT-Sham %.2f P %.3f | LOO %.2f to %.2f | B1 %.2f B2 %.2f\n", h, sum(CP[HLidx[[h]]]), paste(sprintf("%5.2f", v), collapse = " "), s[1], s[4], min(lo), max(lo), d[1], d[2])) } }
cat("\n== number of the 4721 GO sets with sample-score P < 0.05 / < 0.01 (complete centring + size), real and false splits\n")
idx <- lapply(GO, function(s) which(ENT %in% s & CP)); idx <- idx[lengths(idx) >= 10]; Y <- t(sapply(idx, function(x) colMeans(Zs[x, ]) - colMeans(Zs[CP, ]))); Y <- Y[!apply(Y, 1, anyNA), ]
cnt <- sapply(splits, function(a) { p <- { f <- lmFit(Y, model.matrix(~ relab(a) + bat)); t <- f$coef[, 2] / f$sigma / f$stdev.unscaled[, 2]; 2 * pt(-abs(t), 5) }; c(sum(p < .05), sum(p < .01)) }); cat("sets", nrow(Y), "\n"); print(cnt)
cat("\n== no-imputation fit over the 18 splits: calls, min FDR, proteins FDR < 0.05 (first = real)\n"); O <- norm_own(F0)
print(round(sapply(splits, function(a) { r <- suppressWarnings(fitg(O, relab(a))); p <- p.adjust(r$P, "BH"); c(calls = sum(ncall(r)), minFDR = min(p, na.rm = TRUE), nFDR = sum(p < .05, na.rm = TRUE)) }), 3))
cat("\n== KEGG count over 20 seeds: published ranking and size-corrected ranking\n"); g1 <- ranks(fitg(impute(O))); g2 <- ranks(fitg(impute(Zs)))
k <- sapply(1:20, function(s) gsea(g1, KEGG, s)$padj); cat("nPermSimple 1000:", sort(colSums(k < .05, na.rm = TRUE)), "\n"); k <- sapply(1:5, function(s) nsig(gsea(g1, KEGG, s, 1e5))["sig"]); cat("nPermSimple 1e5:", k, "\n"); cat("size-corrected:", sapply(1:20, function(s) nsig(gsea(g2, KEGG, s))["sig"]), "\n")
cat("\n== run order: Sham always before ACT. Chance of one fixed order in 4 blocks:", 2 / 2^4, "\n")
