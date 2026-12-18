# DE checks: approximate contrasts with missing values, imputation seeds, normalisation, edge cases.
# Run: Rscript check_de.R <repo copy>   (reads only; writes nothing). limma 3.66.0.
# Expected: "reproduces committed" TRUE; then the numbers quoted in findings.md.
suppressPackageStartupMessages({library(limma); library(yaml)})
setwd(commandArgs(TRUE)[1]); cfg <- read_yaml("config/config.yaml")
raw <- read.csv("data/processed.csv", check.names = FALSE)
sc <- grep("^(Sham|ACT)_", names(raw), value = TRUE); x <- as.matrix(raw[sc]); rownames(x) <- raw$Protein
group <- factor(sub("_.*","",sc), levels=c("Sham","ACT")); batch <- factor(ifelse(as.integer(sub(".*_","",sc))<=2,"B1","B2"))
x[x==0] <- NA; l <- log2(x)
nS <- rowSums(!is.na(l[,group=="Sham"])); nA <- rowSums(!is.na(l[,group=="ACT"])); keep <- nS>=3|nA>=3
lf <- l[keep,]; nS <- nS[keep]; nA <- nA[keep]; med <- apply(lf,2,median,na.rm=TRUE); ln <- sweep(lf,2,med-median(med))
imp <- function(m, s=1.8, w=.3){for(j in seq_len(ncol(m))){i<-is.na(m[,j]);mu<-mean(m[,j],na.rm=TRUE);sd<-sd(m[,j],na.rm=TRUE);m[i,j]<-rnorm(sum(i),mu-s*sd,w*sd)};m}
D <- model.matrix(~0+group+batch); colnames(D) <- sub("^group","",colnames(D)); K <- makeContrasts(ACT-Sham, levels=D)
D2 <- model.matrix(~group+batch)
old <- function(m) topTable(eBayes(contrasts.fit(lmFit(m,D),K),trend=TRUE),number=Inf,sort.by="none")
new <- function(m) topTable(eBayes(lmFit(m,D2),trend=TRUE),coef="groupACT",number=Inf,sort.by="none")
call <- function(t) ifelse(!is.na(t$P.Value)&t$P.Value<.01&abs(t$logFC)>.5, sign(t$logFC), 0)
set.seed(42); li <- imp(ln); a <- old(li); co <- read.csv("results/ACT_vs_Sham_limma_all.csv"); co <- co[match(rownames(a),co$Protein),]
cat("reproduces committed:", isTRUE(all.equal(a$P.Value, co$P.Value)), "\n")
cat("imputed fit, both parameterisations equal:", max(abs(a$P.Value-new(li)$P.Value)), "\n")
o <- suppressWarnings(old(ln)); n <- suppressWarnings(new(ln)); cp <- call(a); r1 <- cp!=0&call(o)==cp; r2 <- cp!=0&call(n)==cp
cat("robust: committed", sum(co$robust_noimp), " approx contrasts.fit", sum(r1), " exact design", sum(r2), "\n")
nmiss <- rowSums(is.na(ln)); cat("proteins complete", sum(nmiss==0), "with missing", sum(nmiss>0), "imputed values", sum(is.na(ln)), "of", length(ln), "\n")
d <- abs(log10(o$P.Value)-log10(n$P.Value)); cat("noimp P differs >1% rel: ", sum(abs(o$P.Value/n$P.Value-1)>.01,na.rm=TRUE), " max |dlog10P|", max(d,na.rm=TRUE), " max dlogFC", max(abs(o$logFC-n$logFC),na.rm=TRUE),"\n")
cat("noimp calls old/new:", sum(call(o)!=0), sum(call(n)!=0), " noimp FDR<.05 old/new:", sum(o$adj.P.Val<.05,na.rm=TRUE), sum(n$adj.P.Val<.05,na.rm=TRUE), "\n")
w <- which(r1!=r2|cp!=0); print(data.frame(sym=co$SYMBOL[w],mS=4-nS[w],mA=4-nA[w],lfc=a$logFC[w],P=a$P.Value[w],o_lfc=o$logFC[w],o_P=o$P.Value[w],n_lfc=n$logFC[w],n_P=n$P.Value[w],r_old=r1[w],r_new=r2[w]),digits=3,row.names=FALSE)
cat("calls by n missing:\n"); print(table(call=cp, missing=nmiss)); 
cat("noimp-only calls lost under imputation (exact):", sum(call(n)!=0&cp==0), "\n")
cat("\nSEEDS\n"); S <- sapply(1:200,function(s){set.seed(s);call(old(imp(ln)))}); nc <- colSums(S!=0); print(quantile(nc)); cat("up/down median", median(colSums(S>0)), median(colSums(S<0)),"\n")
f <- rowMeans(S==cp)[cp!=0]; cat("published calls: in >=95% seeds", sum(f>=.95), " in <50%", sum(f<.5), " median freq", median(f),"\n")
cat("always called in all seeds", sum(rowMeans(S!=0)==1), " ever called", sum(rowSums(S!=0)>0),"\n")
set.seed(42); pr <- sample(nrow(ln)); set.seed(42); z <- old(imp(ln[pr,])); cat("calls when only rows are shuffled (seed 42):", sum(call(z)!=0), "overlap with published", sum(call(z[rownames(a),])==cp&cp!=0),"\n")
cat("\nNORMALISATION\n"); cc <- nmiss==0; m2 <- apply(lf[cc,],2,median); print(round(rbind(all=med-median(med), complete=m2-median(m2), diff=(med-median(med))-(m2-median(m2))),3))
cat("median logFC, imputed all:", median(a$logFC), " complete:", median(a$logFC[cc]), "\n")
b <- old(sweep(li*0+lf[rownames(li),],2,m2-median(m2))[cc,]); cat("complete proteins, n=",sum(cc)," logFC>0 share, published norm:", mean(a$logFC[cc]>0), " complete-case norm:", mean(b$logFC>0),"\n")
cat("cor logFC~AveExpr all/complete:", cor(a$logFC,a$AveExpr), cor(a$logFC[cc],a$AveExpr[cc]),"\n")
cat("FDR<.05 any:", sum(a$adj.P.Val<.05), "min FDR", min(a$adj.P.Val), "; P<.01 without FC cut:", sum(a$P.Value<.01),"\n")
cat("\nEDGE: 1 DE protein -> li[ids,] is matrix?", is.matrix(li[rownames(li)[1],]), "\n")
