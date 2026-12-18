# Q1 and Q3: GSEA under several normalisations, with and without removal of the protein-size trend (three ways).
# Run: Rscript 02_gsea_variants.R <clone> <work>  (about 2 min, 4 threads). Expected: see 02_gsea_variants.out.txt
source(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "common.R"))
MR <- ENT %in% unlist(S$go[c("GO:0005739", "GO:0005840")])
q <- function(M) normalizeBetweenArrays(M, "quantile"); cyc <- function(M) normalizeCyclicLoess(M, method = "fast")
Ns <- list(own = norm_own(F0), complete = norm_cp(F0), quantile = q(F0), cycloess = cyc(F0))
rr <- list()
for (n in names(Ns)) { rr[[n]] <- fitg(impute(Ns[[n]])); rr[[paste0(n, "+size")]] <- fitg(impute(size_loess(Ns[[n]]))) }
rr[["own+size(no mito/ribo in curve)"]] <- fitg(impute(size_loess(Ns$own, exclude = MR)))
sup <- suppressWarnings; rr[["own, no imputation"]] <- sup(fitg(Ns$own)); rr[["complete, no imputation"]] <- sup(fitg(Ns$complete)); rr[["complete, no imputation+size"]] <- sup(fitg(size_loess(Ns$complete)))
sub <- function(M) { r <- fitg(M[CP, ]); o <- rr$own; o[] <- NA; o[CP, ] <- r; o }
rr[["complete proteins only"]] <- sub(Ns$complete); rr[["complete proteins only+size"]] <- sub(size_loess(Ns$complete))
# covariate on logFC: residual of logFC on mass, tested with the protein's own moderated SE
cv <- function(r) { ok <- !is.na(LM) & !is.na(r$logFC); l <- loess(r$logFC[ok] ~ LM[ok], span = .5); r$logFC[!ok] <- NA; r$logFC[ok] <- residuals(l); r$t <- r$logFC / r$se; r$P <- 2 * pt(-abs(r$t), r$df); r }
rr[["own, logFC residual on mass"]] <- cv(rr$own); rr[["complete, logFC residual on mass"]] <- cv(rr$complete)
gl <- lapply(rr, ranks); gl[["own, ranked by logFC"]] <- ranks(rr$own, rr$own$logFC); gl[["own, ranked by moderated t"]] <- ranks(rr$own, rr$own$t)
g <- parallel::mclapply(gl, function(x) list(go = gsea(x, GO), k = gsea(x, KEGG)), mc.cores = 4); saveRDS(g, file.path(work, "gsea_variants.rds"))
pub <- read.csv(file.path(repo, "results/gsea_GO.csv")); pk <- read.csv(file.path(repo, "results/gsea_KEGG.csv"))
kept <- function(x, p) sum(sapply(seq_len(nrow(p)), function(i) { h <- x[x$pathway == p$ID[i], ]; nrow(h) == 1 && !is.na(h$padj) && h$padj < .05 && sign(h$NES) == sign(p$NES[i]) }))
tab <- t(sapply(names(g), function(n) { x <- g[[n]]; r <- rr[[n]]; c(if (is.null(r)) c(up = NA, down = NA) else ncall(r), medLFC = if (is.null(r)) NA else round(median(r$logFC, na.rm = TRUE), 3), GO = nsig(x$go), kept104 = kept(x$go, pub), KEGG = nsig(x$k), kept12 = kept(x$k, pk)) }))
print(tab)
cat("\nHeadline sets: signed adjusted P (sign = direction in ACT)\n")
h <- sapply(g, function(x) { z <- rbind(x$go, x$k); z <- z[match(HL, z$pathway), ]; ifelse(is.na(z$padj), NA, paste0(ifelse(z$NES > 0, "+", "-"), signif(z$padj, 2))) }); rownames(h) <- names(HL); print(noquote(t(h)))
cat("\nGO terms significant in all size-corrected variants of the four normalisations:\n"); sc <- paste0(names(Ns), "+size")
ids <- Reduce(intersect, lapply(g[sc], function(x) x$go$pathway[which(x$go$padj < .05)])); y <- g[["complete+size"]]$go; y <- y[y$pathway %in% ids, ]; y <- y[order(y$padj), ]; y$published <- y$pathway %in% pub$ID; print(y[, c("name", "size", "NES", "padj", "published")], row.names = FALSE)
cat("\nSize-matched permutation on the published ranking (20 mass bins; analytic mean/variance, BH over sets; headline checked with 10000 draws)\n")
s <- gl$own; m <- LM[match(names(s), ENT)]; s <- s[!is.na(m)]; m <- m[!is.na(m)]; b <- cut(m, quantile(m, 0:20/20), include.lowest = TRUE, labels = FALSE)
mu <- tapply(s, b, mean); v <- tapply(s, b, var); Nb <- tabulate(b, 20)
sm <- function(sets, one = FALSE) { bb <- if (one) rep(1, length(s)) else b; M <- tapply(s, bb, mean); V <- tapply(s, bb, var); NN <- tabulate(bb, max(bb))
  o <- t(sapply(sets, function(x) { k <- names(s) %in% x; n <- tabulate(bb[k], max(bb)); z <- (sum(s[k]) - sum(n * M)) / sqrt(sum(n * V * (1 - n / NN))); c(z = z, p = 2 * pnorm(-abs(z))) })); data.frame(o, padj = p.adjust(o[, "p"], "BH")) }
for (nm in c("GO", "KEGG")) { A1 <- sm(get(nm), TRUE); A2 <- sm(get(nm)); cat(nm, "unmatched random sets:", sum(A1$padj < .05), "(up", sum(A1$padj < .05 & A1$z > 0), ") ; size matched:", sum(A2$padj < .05), "(up", sum(A2$padj < .05 & A2$z > 0), ")\n") ; assign(paste0("S1", nm), A1); assign(paste0("S2", nm), A2) }
set.seed(1); dr <- t(sapply(HL, function(i) { k <- names(s) %in% c(S$go[[i]], S$kegg[[i]]); n <- tabulate(b[k], 20); pl <- split(s, b); e <- replicate(10000, sum(unlist(lapply(which(n > 0), function(j) pl[[j]][sample.int(length(pl[[j]]), n[j])])))); x <- rbind(S1GO, S1KEGG)[i, ]; y <- rbind(S2GO, S2KEGG)[i, ]; c(z_unmatched = x$z, padj_unmatched = x$padj, z_matched = y$z, padj_matched = y$padj, p_draws = (1 + sum(abs(e - mean(e)) >= abs(sum(s[k]) - mean(e)))) / 10001) })); rownames(dr) <- names(HL); print(signif(dr, 2))
cat("\nDo mass curves from unrelated protein classes agree? (per sample, complete proteins; mito/ribosome vs the rest; correlation of the two fitted curves over 10-100 kDa)\n")
Z <- Ns$complete; D <- (Z - rowMeans(Z)); gr <- seq(1, 2, .05); cu <- function(k, j) predict(loess(D[k, j] ~ LM[k], span = .6, control = loess.control(surface = "direct")), gr)
k1 <- which(CP & MR & !is.na(LM)); k2 <- which(CP & !MR & !is.na(LM)); print(round(setNames(sapply(1:8, function(j) cor(cu(k1, j), cu(k2, j))), cols), 2))
