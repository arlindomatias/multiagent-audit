# What the recommended main analysis gives: complete-protein centring, no imputation, proteins with >= 6 of 8 values, over the 18 splits.
# Run: Rscript 07_recommended_fit.R <clone> <work>. Expected: see 07_recommended_fit.out.txt
source(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "common.R"))
k <- rowSums(is.na(F0)) <= 2; for (n in c("complete", "complete + batch weights", "own")) { M <- (if (n == "own") norm_own(F0) else norm_cp(F0))[k, ]
  s <- sapply(splits, function(a) { g <- relab(a); w <- if (grepl("weights", n)) arrayWeights(M[rowSums(is.na(M)) == 0, ], model.matrix(~ g + bat), var.group = bat); r <- suppressWarnings(fitg(M, g, w = w)); p <- p.adjust(r$P, "BH"); if (identical(a, splits[[1]])) cat(n, ": top", SYM[k][which.min(p)], "proteins", nrow(M), "\n"); c(P01 = sum(r$P < .01, na.rm = TRUE), minFDR = min(p, na.rm = TRUE), nFDR = sum(p < .05, na.rm = TRUE)) }); print(round(s, 3)) }
