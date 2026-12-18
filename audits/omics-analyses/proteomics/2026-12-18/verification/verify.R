# Orchestrator's independent re-run of the Critical and High findings (own code, not the agents' scripts).
# Run from the root of a clone at a5f4aa4, in the project's limma environment:
#   Rscript verify.R <folder with mmu_link_pathway.tsv> > verify.txt
# Differs from statistics-reviewer: pinned environment (limma 3.68.5), clusterProfiler::gseGO as in the pipeline, and a mass
# correction without a smoother (median logFC of 20 equal-size mass bins, bins defined on complete proteins).
suppressPackageStartupMessages({library(limma); library(dplyr); library(clusterProfiler); library(org.Mm.eg.db)})
kegg <- read.delim(file.path(commandArgs(TRUE)[1], "mmu_link_pathway.tsv"), header = FALSE, colClasses = "character")
kegg[[1]] <- sub("^path:", "", kegg[[1]]); kegg[[2]] <- sub("^mmu:", "", kegg[[2]])
raw <- read.csv("data/processed.csv", check.names = FALSE)
sc <- c(paste0("Sham_", 1:4), paste0("ACT_", 1:4)); X <- as.matrix(raw[, sc]); rownames(X) <- raw$Protein
X[X == 0] <- NA; X <- log2(X); G <- factor(rep(c("Sham", "ACT"), each = 4), levels = c("Sham", "ACT")); B <- factor(rep(c("B1","B1","B2","B2"), 2))
k <- rowSums(!is.na(X[, 1:4])) >= 3 | rowSums(!is.na(X[, 5:8])) >= 3; X <- X[k, ]; a <- raw[k, ]
mass <- as.numeric(a[["Mol. weight [kDa]"]]); mass[mass == 0] <- NA; full <- rowSums(is.na(X)) == 0
centre <- function(M, own = TRUE) { m <- apply(if (own) M else M[full, ], 2, median, na.rm = TRUE); sweep(M, 2, m - median(m)) }
imp <- function(m) { set.seed(42); for (j in seq_len(ncol(m))) { i <- is.na(m[, j]); mu <- mean(m[, j], na.rm = TRUE); s <- sd(m[, j], na.rm = TRUE)
  m[i, j] <- rnorm(sum(i), mu - 1.8 * s, 0.3 * s) }; m }
fit <- function(M, g = G) { f <- eBayes(lmFit(M, model.matrix(~ g + B)), trend = TRUE); data.frame(Protein = rownames(M), logFC = f$coef[, 2], P = f$p.value[, 2], t = f$t[, 2]) }
calls <- function(r) c(up = sum(r$P < .01 & r$logFC > .5), down = sum(r$P < .01 & r$logFC < -.5))
sym <- sub(";.*", "", a[["Gene names"]]); map <- suppressWarnings(suppressMessages(bitr(unique(sym[sym != ""]), "SYMBOL", "ENTREZID", org.Mm.eg.db)))
rk <- function(r) { r$SYMBOL <- sym; e <- inner_join(r, map, by = "SYMBOL", relationship = "many-to-many") %>% group_by(ENTREZID) %>% slice_min(P, n = 1, with_ties = FALSE) %>% ungroup()
  sort(setNames(e$s, e$ENTREZID), decreasing = TRUE) }
go <- function(r, cut = .05) { set.seed(42); as.data.frame(suppressWarnings(suppressMessages(gseGO(rk(r), ont = "ALL", keyType = "ENTREZID", OrgDb = org.Mm.eg.db, minGSSize = 10, maxGSSize = 500, pvalueCutoff = cut, eps = 0, verbose = FALSE)))) }
kg <- function(r) { set.seed(42); as.data.frame(suppressWarnings(suppressMessages(GSEA(rk(r), TERM2GENE = kegg, minGSSize = 10, maxGSSize = 500, pvalueCutoff = 1, eps = 0, verbose = FALSE)))) }
score <- function(r) { r$s <- sign(r$logFC) * -log10(r$P); r }
rho <- function(x, i = TRUE) round(cor(x[i], mass[i], method = "spearman", use = "complete.obs"), 2)
HG <- c(inner_membrane = "GO:0005743", OXPHOS = "GO:0006119", cytosolic_ribosome = "GO:0022626", G_protein = "GO:0003925", chromatin_org = "GO:0006325", chromatin_binding = "GO:0003682")
HK <- c(K_OXPHOS = "mmu00190", K_ribosome = "mmu03010", K_Alzheimer = "mmu05010", K_Parkinson = "mmu05012", K_ALS = "mmu05014", K_Huntington = "mmu05016")
show <- function(lab, r) { g <- go(r, 1); q <- kg(r); cat(sprintf("%-34s GO %d (%d up/%d down), KEGG %d\n", lab, sum(g$p.adjust < .05), sum(g$p.adjust < .05 & g$NES > 0), sum(g$p.adjust < .05 & g$NES < 0), sum(q$p.adjust < .05)))
  print(signif(c(setNames(g$p.adjust[match(HG, g$ID)], names(HG)), setNames(q$p.adjust[match(HK, q$ID)], names(HK))), 2)); invisible(g) }
cat("limma", as.character(packageVersion("limma")), "\n\n== 1. Published model\n")
L <- imp(centre(X)); r0 <- score(fit(L)); pub <- read.csv("results/ACT_vs_Sham_limma_all.csv")
cat("max logFC difference from the published table:", max(abs(r0$logFC - pub$logFC[match(r0$Protein, pub$Protein)])), "\ncalls", calls(r0), " P<0.01:", sum(r0$P < .01), " expected:", round(.01 * nrow(r0)), " min FDR:", round(min(p.adjust(r0$P, "BH")), 3), "\n")
cat("\n== 2. Mass trend (Spearman logFC vs mass)\n"); N <- centre(X)
cat("all", rho(r0$logFC), " complete", rho(r0$logFC, full), " batch1", rho(rowMeans(N[, 5:6]) - rowMeans(N[, 1:2]), full), " batch2", rho(rowMeans(N[, 7:8]) - rowMeans(N[, 3:4]), full), "\n")
ab <- rowMeans(N); cat("alternative: abundance. Partial rho given abundance (complete):", { z <- function(v) resid(lm(rank(v[full & !is.na(mass)]) ~ rank(ab[full & !is.na(mass)]))); round(cor(z(r0$logFC), z(mass)), 2) }, "\n")
cat("within-group pairs (complete):\n"); pr <- list(Sham1_2 = c(1,2), Sham3_4 = c(3,4), ACT1_2 = c(5,6), ACT3_4 = c(7,8)); print(sapply(pr, \(p) rho(N[, p[1]] - N[, p[2]], full)))
cat("largest Up call (kDa):", max(mass[r0$P < .01 & r0$logFC > .5]), " tested proteins at or below it:", round(100 * mean(mass <= max(mass[r0$P < .01 & r0$logFC > .5]), na.rm = TRUE)), "%\n")
cat("\n== 3. False labels (18 batch-balanced splits, 1 = real), pipeline gseGO\n")
sp <- list(); for (i in combn(4, 2, simplify = FALSE)) for (j in combn(4, 2, simplify = FALSE)) { s <- c(c(1,2,5,6)[i], c(3,4,7,8)[j]); if (8 %in% s) sp <- c(sp, list(s)) }
sp <- sp[order(-sapply(sp, \(s) sum(s > 4)))]
tb <- t(sapply(sp, \(s) { r <- score(fit(L, factor(ifelse(1:8 %in% s, "T", "C"), levels = c("C", "T")))); g <- go(r); c(true = sum(s > 4), calls = sum(calls(r)), rho = rho(r$logFC), GO = nrow(g)) })); print(tb)
cat("rank of the real labels: calls", sum(tb[, "calls"] >= tb[1, "calls"]), "of 18; GO", sum(tb[, "GO"] >= tb[1, "GO"]), "of 18; |rho|", sum(abs(tb[, "rho"]) >= abs(tb[1, "rho"])), "of 18\n")
cat("\n== 4. Enrichment by specification (adjusted P)\n"); g0 <- show("published", r0)
L2 <- imp(centre(X, FALSE)); r2 <- score(fit(L2)); cat("\ncalls with complete-protein centring:", calls(r2), " median logFC", round(median(r0$logFC), 3), "->", round(median(r2$logFC), 3), "\n"); show("complete-protein centring", r2)
bins <- cut(mass, quantile(mass[full], seq(0, 1, .05), na.rm = TRUE) + c(-1e6, rep(0, 19), 1e6)); corr <- function(r) { ok <- !is.na(bins); m <- tapply(r$t[full & ok], bins[full & ok], median); r <- r[, ]; r$s <- ifelse(ok, r$t - m[bins], r$t); r }
cat("\n"); g3 <- show("mass bins removed, own centring", corr(r0)); cat("published GO terms left:", length(intersect(g0$ID[g0$p.adjust < .05], g3$ID[g3$p.adjust < .05])), "\n\n"); r4 <- r0; r4$s <- r0$t; show("control: ranked by t, no correction", r4); cat("\n"); show("mass bins removed, complete centring", corr(r2))
cat("\n== 5. camera, estimated correlation\n"); sets <- c(lapply(HG, \(i) AnnotationDbi::get(i, org.Mm.egGO2ALLEGS)), lapply(HK, \(i) kegg[[2]][kegg[[1]] == i])); en <- map$ENTREZID[match(sym, map$SYMBOL)]
print(camera(L, lapply(sets, \(s) which(en %in% s)), model.matrix(~ G + B), contrast = 2, inter.gene.cor = NA, trend.var = TRUE)[, c("NGenes", "Correlation", "Direction", "PValue", "FDR")], digits = 2)
