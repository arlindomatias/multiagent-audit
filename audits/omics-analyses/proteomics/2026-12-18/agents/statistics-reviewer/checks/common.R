# Shared helpers for the statistics-reviewer checks. Not run on its own; every check sources it.
# Run every check as: Rscript <path to checks>/<check>.R <clone of the repo at a5f4aa4> <work folder> [<KEGG folder>]
# It reads only the clone and writes only to the work folder.
suppressPackageStartupMessages({library(limma); library(fgsea); library(org.Mm.eg.db); library(GO.db); library(AnnotationDbi)})
options(width = 200, digits = 4)
aa <- commandArgs(TRUE); repo <- aa[1]; work <- aa[2]
kegg_dir <- if (length(aa) > 2) aa[3] else file.path(repo, "cache/kegg")
P <- read.csv(file.path(repo, "data/processed.csv"), check.names = FALSE)
cols <- c(paste0("Sham_", 1:4), paste0("ACT_", 1:4))
RAW <- as.matrix(P[, cols]); rownames(RAW) <- P$Protein; RAW[RAW == 0] <- NA; RAW <- log2(RAW)
grp <- factor(sub("_.*", "", cols), levels = c("Sham", "ACT")); bat <- factor(rep(c("B1","B1","B2","B2"), 2))
pass <- function(g) rowSums(!is.na(RAW[, g])) >= 3
keep <- pass(1:4) | pass(5:8)
F0 <- RAW[keep, ]; CP <- rowSums(is.na(F0)) == 0
ix <- match(rownames(F0), P$Protein); SYM <- P[["Gene names"]][ix]
MW <- suppressWarnings(as.numeric(P[["Mol. weight [kDa]"]]))[ix]; MW[MW == 0] <- NA; LM <- log10(MW)
LEN <- suppressWarnings(as.numeric(P[["Sequence length"]]))[ix]
sweepmed <- function(M, s) sweep(M, 2, s - median(s))
norm_own <- function(M) sweepmed(M, apply(M, 2, median, na.rm = TRUE))                 # pipeline
norm_cp  <- function(M) sweepmed(M, apply(M[rowSums(is.na(M)) == 0, ], 2, median))     # complete proteins
impute <- function(m, seed = 42) { if (!is.null(seed)) set.seed(seed)
  for (j in seq_len(ncol(m))) { k <- is.na(m[, j]); mu <- mean(m[, j], na.rm = TRUE); s <- sd(m[, j], na.rm = TRUE)
    m[k, j] <- rnorm(sum(k), mu - 1.8 * s, 0.3 * s) }; m }
# group coefficient, full-rank treatment design (exact with missing values)
fitg <- function(M, g = grp, b = bat, w = NULL, trend = TRUE, robust = FALSE) {
  d <- if (is.null(b)) model.matrix(~ g) else model.matrix(~ g + b)
  f <- eBayes(if (is.null(w)) lmFit(M, d) else lmFit(M, d, weights = w), trend = trend, robust = robust)
  data.frame(logFC = f$coef[, 2], t = f$t[, 2], P = f$p.value[, 2], se = (f$stdev.unscaled[, 2] * sqrt(f$s2.post)), A = f$Amean, df = f$df.total) }
ncall <- function(r) c(up = sum(r$P < .01 & r$logFC > .5, na.rm = TRUE), down = sum(r$P < .01 & r$logFC < -.5, na.rm = TRUE))
# size correction: per sample loess of the deviation from the protein mean on log10 mass; complete proteins define the curve
size_loess <- function(M, span = .5, exclude = NULL) { ok <- !is.na(LM); cc <- ok & rowSums(is.na(M)) == 0
  if (!is.null(exclude)) cc <- cc & !exclude
  D <- M - rowMeans(M)
  for (j in 1:ncol(M)) { l <- loess(y ~ x, data.frame(y = D[cc, j], x = LM[cc]), span = span, control = loess.control(surface = "direct"))
    M[ok, j] <- M[ok, j] - predict(l, data.frame(x = LM[ok])) }
  M }
# gene sets
ksym <- suppressMessages(AnnotationDbi::select(org.Mm.eg.db, unique(SYM[SYM != "" & !is.na(SYM)]), "ENTREZID", "SYMBOL")); ksym <- ksym[!is.na(ksym$ENTREZID), ]
ENT <- ksym$ENTREZID[match(SYM, ksym$SYMBOL)]
sfile <- file.path(work, "sets.rds")
if (!file.exists(sfile)) {
  g <- suppressMessages(AnnotationDbi::select(org.Mm.eg.db, keys(org.Mm.eg.db, "GOALL"), "ENTREZID", "GOALL")); g <- unique(g[, c("GOALL", "ENTREZID")])
  go <- split(g$ENTREZID, g$GOALL); gn <- suppressMessages(AnnotationDbi::select(GO.db, names(go), c("TERM", "ONTOLOGY"), "GOID"))
  l <- read.delim(file.path(kegg_dir, "mmu_link_pathway.tsv"), header = FALSE); kk <- split(sub("mmu:", "", l$V2), sub("path:", "", l$V1))
  k <- read.delim(file.path(kegg_dir, "mmu_list_pathway.tsv"), header = FALSE)
  saveRDS(list(go = go, goname = setNames(gn$TERM, gn$GOID), kegg = kk, keggname = setNames(sub(" - Mus.*", "", k$V2), sub("path:", "", k$V1))), sfile) }
S <- readRDS(sfile)
trim <- function(s) { n <- sapply(s, function(x) sum(x %in% ENT)); s[n >= 10 & n <= 500] }
GO <- trim(S$go); KEGG <- trim(S$kegg); NAMES <- c(S$goname, S$keggname)
# ranking as in the pipeline: signed -log10 P, smallest P per gene
ranks <- function(r, stat = sign(r$logFC) * -log10(r$P)) { o <- order(r$P); o <- o[!is.na(ENT[o]) & !is.na(stat[o]) & !duplicated(ENT[o])]
  sort(setNames(stat[o], ENT[o]), decreasing = TRUE) }
gsea <- function(gl, sets, seed = 42, nps = 1000) { set.seed(seed)
  x <- suppressWarnings(fgseaMultilevel(sets, gl, minSize = 10, maxSize = 500, eps = 0, nPermSimple = nps, BPPARAM = BiocParallel::SerialParam()))
  x <- as.data.frame(x)[, c("pathway", "pval", "padj", "NES", "size")]; x$name <- NAMES[x$pathway]; x }
nsig <- function(x) c(sig = sum(x$padj < .05, na.rm = TRUE), up = sum(x$padj < .05 & x$NES > 0, na.rm = TRUE), down = sum(x$padj < .05 & x$NES < 0, na.rm = TRUE))
# headline sets of README and report
HL <- c(inner_membrane = "GO:0005743", OXPHOS_GO = "GO:0006119", cyt_ribosome = "GO:0022626", ribosome_struct = "GO:0003735", synaptic_translation = "GO:0140241",
        G_protein_activity = "GO:0003925", chromatin_binding = "GO:0003682", histone_binding = "GO:0042393", chromatin_org = "GO:0006325", DNA_binding = "GO:0003677",
        KEGG_OXPHOS = "mmu00190", KEGG_ribosome = "mmu03010", KEGG_Alzheimer = "mmu05010", KEGG_Parkinson = "mmu05012", KEGG_ALS = "mmu05014",
        KEGG_Huntington = "mmu05016", KEGG_prion = "mmu05020", KEGG_multi_neurodeg = "mmu05022")
ALL <- c(GO, KEGG); HLidx <- lapply(HL, function(i) which(ENT %in% S$go[[i]] | ENT %in% S$kegg[[i]]))
# label splits balanced inside each batch (18 unordered; number 1 is the real one)
splits <- local({ B1 <- c(1,2,5,6); B2 <- c(3,4,7,8); o <- list()
  for (i in combn(4, 2, simplify = FALSE)) for (j in combn(4, 2, simplify = FALSE)) { a <- sort(c(B1[i], B2[j])); if (8 %in% a) o <- c(o, list(a)) }
  r <- sapply(o, function(a) sum(a > 4)); o[order(-r)] })
relab <- function(a) factor(ifelse(1:8 %in% a, "ACT", "Sham"), levels = c("Sham", "ACT"))
n_true <- sapply(splits, function(a) sum(a > 4))   # 4 = real labels, 2 = orthogonal to the real labels, 3 = partly correlated
