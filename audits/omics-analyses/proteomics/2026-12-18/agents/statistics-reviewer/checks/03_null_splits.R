# Q2: the pipeline on the 18 label splits balanced inside each batch (1 real, 17 false), plus camera / fry / roast and sample-level set scores.
# Run: Rscript 03_null_splits.R <clone> <work>  (about 3 min, 4 threads). Expected: see 03_null_splits.out.txt
source(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "common.R"))
refit <- function(a, nf, size) { g <- relab(a); kp <- rowSums(!is.na(RAW[, a])) >= 3 | rowSums(!is.na(RAW[, -a])) >= 3   # the filter also uses the labels
  M <- nf(RAW[kp, ]); i <- match(rownames(M), P$Protein)
  E <<- ksym$ENTREZID[match(P[["Gene names"]][i], ksym$SYMBOL)]; L <- suppressWarnings(as.numeric(P[["Mol. weight [kDa]"]]))[i]; L[L == 0] <- NA
  ENT <<- E; LM <<- log10(L); if (size) M <- size_loess(M); M <- impute(M); r <- fitg(M, g)
  gl <- ranks(r); go <- gsea(gl, GO); k <- gsea(gl, KEGG); d <- model.matrix(~ g + bat); ig <- lapply(GO, function(s) which(E %in% s))
  ca <- camera(M, ig, d, contrast = 2, inter.gene.cor = .01, trend.var = TRUE); cn <- camera(M, ig, d, contrast = 2, inter.gene.cor = NA, trend.var = TRUE); fr <- fry(M, ig, d, contrast = 2)
  h <- lapply(HL, function(i) which(E %in% S$go[[i]] | E %in% S$kegg[[i]])); z <- rbind(go, k); z <- z[match(HL, z$pathway), ]
  hc <- camera(M, h, d, contrast = 2, inter.gene.cor = NA, trend.var = TRUE, sort = FALSE); hf <- fry(M, h, d, contrast = 2, sort = "none")
  sc <- t(sapply(h, function(x) { v <- colMeans(M[x, ]) - colMeans(M[-x, ]); s <- summary(lm(v ~ g + bat))$coef[2, ]; c(s[1], p = unname(s[4])) }))
  list(n = c(ncall(r), P01 = sum(r$P < .01), minFDR = min(p.adjust(r$P, "BH")), med = median(r$logFC), rho = cor(r$logFC, LM, method = "s", use = "c"), GO = nsig(go), KEGG = nsig(k), cam01 = sum(ca$FDR < .05), camNA = sum(cn$FDR < .05), fry = sum(fr$FDR < .05)),
       h = data.frame(gsea = z$padj, NES = z$NES, camP = hc$PValue, cor = hc$Correlation, fryP = hf$PValue, frymix = hf$PValue.Mixed, score = sc[, 1], scoreP = sc[, 2], row.names = names(HL))) }
V <- list("pipeline (own median)" = list(norm_own, FALSE), "own median + size" = list(norm_own, TRUE), "complete-protein median" = list(norm_cp, FALSE), "complete-protein median + size" = list(norm_cp, TRUE))
for (v in names(V)) { x <- parallel::mclapply(splits, function(a) refit(a, V[[v]][[1]], V[[v]][[2]]), mc.cores = 4, mc.preschedule = FALSE); if (any(sapply(x, inherits, "try-error"))) stop(x)
  saveRDS(x, file.path(work, paste0("null_", gsub("[^a-z]", "", v), ".rds"))); T <- data.frame(nACT = n_true, t(sapply(x, `[[`, "n"))); cat("\n#####", v, " (row 1 = real labels; nACT 2 = orthogonal to the real labels)\n"); print(round(T, 3), row.names = FALSE)
  for (w in c("up", "down")) T[[w]] <- as.numeric(T[[w]]); T$calls <- T$up + T$down
  cat("real vs false (median, range), and rank p = share of 18 splits >= real:\n"); for (w in c("calls", "GO.sig", "KEGG.sig", "cam01", "camNA", "fry")) cat(sprintf("  %-8s real %g | false median %g (%g-%g) | orthogonal median %g | p %.2f\n", w, T[1, w], median(T[-1, w]), min(T[-1, w]), max(T[-1, w]), median(T[T$nACT == 2, w]), mean(T[[w]] >= T[1, w])))
  H <- x[[1]]$h; H$relabel_p <- sapply(rownames(H), function(i) mean(sapply(x, function(y) abs(y$h[i, "score"])) >= abs(H[i, "score"]) - 1e-9)); H$n_false_gsea_sig <- sapply(rownames(H), function(i) sum(sapply(x[-1], function(y) y$h[i, "gsea"] < .05), na.rm = TRUE)); print(signif(H, 2)) }
cat("\nroast, real labels, pipeline matrix, 9999 rotations\n"); ENT <- ksym$ENTREZID[match(SYM, ksym$SYMBOL)]; set.seed(1); M <- impute(norm_own(F0)); print(mroast(M, HLidx, model.matrix(~ grp + bat), contrast = 2, nrot = 9999, sort = "none")[, c("NGenes", "Direction", "PValue", "FDR", "PValue.Mixed")])
