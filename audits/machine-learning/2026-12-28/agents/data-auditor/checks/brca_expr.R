# Run from brca_tumor_normal_classification/ with: conda run -n ml Rscript <this file>
# Expected: 1212 x 20531 log2 matrix, finite, no identical rows; prints QC, batch and copy-number counts.
x <- readRDS("data/expression.rds"); s <- read.csv("data/samples.csv"); t <- read.csv("data/train_test_split.csv")
cat("dim", dim(x), "nonfinite", sum(!is.finite(x)), "range", range(x), "ids match", identical(rownames(x), s$sample_id), "\n")
cat("dup rows", sum(duplicated(x)), "\n")
tr <- s$sample_id %in% t$sample_id[t$set == "train"]
const <- apply(x[tr, ], 2, function(v) max(v) == min(v))
cat("constant in train", sum(const), "constant in all", sum(apply(x, 2, function(v) max(v) == min(v))), "\n")
b <- do.call(rbind, strsplit(s$sample_id, "-"))
plate <- b[, 6]; tss <- b[, 2]; vial <- substr(b[, 4], 3, 3)
cat("vial:\n"); print(table(vial, s$class))
tab <- table(plate, s$class); cat("plates", nrow(tab), "plates without normals", sum(tab[, "Normal"] == 0), "tumors in them", sum(tab[tab[, "Normal"] == 0, "Tumor"]), "\n")
tt <- table(tss, s$class); cat("TSS", nrow(tt), "TSS without normals", sum(tt[, "Normal"] == 0), "tumors in them", sum(tt[tt[, "Normal"] == 0, "Tumor"]), "\n")
v <- order(apply(x, 2, var), decreasing = TRUE)[1:5000]
C <- cor(t(x[, v])); diag(C) <- NA
med <- apply(C, 1, median, na.rm = TRUE)
for (cl in c("Tumor", "Normal")) { m <- med[s$class == cl]; cat(cl, "median r quantiles", quantile(m, c(0, .01, .5)), "\n") }
cat("lowest:\n"); print(head(sort(med), 5))
cat("pairs r>0.99", sum(C > 0.99, na.rm = TRUE) / 2, "max", max(C, na.rm = TRUE), "\n")
cn <- read.delim("results/copy_number/per_sample.tsv")
k <- paste(cn$group, cn$class)
cat("CN rows", nrow(cn), "unique ids", length(unique(cn$sample_id)), "patients", length(unique(cn$group)), "patient-class with >1 sample", sum(table(k) > 1), "\n")
print(table(cn$type_code, cn$class))
cat("expression patients with CN", sum(unique(s$group) %in% cn$group), "\n")
