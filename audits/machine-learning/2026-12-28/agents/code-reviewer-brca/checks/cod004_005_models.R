# Run from: $HOME/github/machine-learning/brca_tumor_normal_classification (read-only)
# Command: .snakemake/conda/282c9a6a1f3bedc256866a83f7daf819_/bin/Rscript <this file>
# Expected: svm_radial decision-function vs predicted labels differ in 1 test sample (2 errors vs 1);
#           rf FIGF scaled importance 11.04 vs raw 0.0129; pamr threshold 43.66, 7 genes
suppressPackageStartupMessages({library(data.table);library(e1071);library(pamr);library(cluster)})
P <- "."
X <- readRDS(file.path(P,"data/expression.rds")); s <- fread(file.path(P,"data/train_test_split.csv")); sm <- fread(file.path(P,"data/samples.csv")); f <- fread(file.path(P,"data/features.csv"))
cat("types\n"); print(table(sm$type_code))
cat("group overlap", length(intersect(s[set=="train"]$group, s[set=="test"]$group)), "\n")
cat("all-zero genes", sum(colSums(X!=0)==0), " detected<10pct", sum(colMeans(X>0)<0.1), " dup symbols", sum(duplicated(f$symbol)), "\n")
for (m in c("svm_linear","svm_radial")) { fit <- readRDS(file.path(P,"data/models",paste0(m,".rds"))); Xt <- X[s$set=="test", colnames(fit$SV)]; y <- s$class[s$set=="test"]
 dec <- predict(fit, Xt); pr <- predict(fit, Xt, probability=TRUE); cat(m, "decision vs prob labels differ:", sum(dec!=pr), "\n"); cat("decision"); print(table(dec,y)); cat("platt"); print(table(as.vector(pr),y)) }
for (m in c("rf")) { suppressPackageStartupMessages(library(randomForest)); fit <- readRDS(file.path(P,"data/models/rf.rds")); print(head(cbind(scaled=importance(fit)[,"MeanDecreaseAccuracy"], raw=importance(fit,scale=FALSE)[,"MeanDecreaseAccuracy"])[order(-importance(fit)[,"MeanDecreaseAccuracy"]),],20)) }
p <- readRDS(file.path(P,"data/models/pamr.rds")); print(p$threshold); print(p$cv[p$cv$balanced_error==min(p$cv$balanced_error)]); print(nrow(fread(file.path(P,"results/classification/pamr_genes.tsv"))))
