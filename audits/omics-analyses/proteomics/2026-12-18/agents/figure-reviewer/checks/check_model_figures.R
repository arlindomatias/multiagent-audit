# Run from the root of a clone of the audited commit (writes nothing there):
#   Rscript <this file> [folder for redrawn demonstration figures]
# Expected output: check_model_figures.out.txt (limma 3.66.0; model table reproduced within 1e-6).
suppressPackageStartupMessages({library(limma); library(yaml)})
out <- commandArgs(TRUE); cfg <- read_yaml("config/config.yaml"); set.seed(cfg$seed)
raw <- read.csv("data/processed.csv", check.names=FALSE)
sc <- grep("^(Sham|ACT)_", names(raw), value=TRUE); m <- as.matrix(raw[,sc]); rownames(m) <- raw$Protein
m[m==0] <- NA; m <- log2(m); g <- factor(sub("_.*","",sc), levels=c("Sham","ACT"))
b <- factor(ifelse(as.integer(sub(".*_","",sc))<=2,"B1","B2"))
v <- sapply(levels(g), function(k) rowSums(!is.na(m[,g==k]))); f <- m[apply(v>=3,1,any),]
md <- apply(f,2,median,na.rm=TRUE); n <- sweep(f,2,md-median(md)); imp <- n
for(j in 1:8){w <- is.na(n[,j]); imp[w,j] <- rnorm(sum(w), mean(n[,j],na.rm=TRUE)-1.8*sd(n[,j],na.rm=TRUE), .3*sd(n[,j],na.rm=TRUE))}
fitp <- function(x,g){d <- model.matrix(~0+g+b); colnames(d) <- c("Sham","ACT","b")
  eBayes(contrasts.fit(lmFit(x,d), makeContrasts(ACT-Sham,levels=d)), trend=TRUE)}
fit <- fitp(imp,g); tt <- read.csv("results/ACT_vs_Sham_limma_all.csv"); i <- match(rownames(imp),tt$Protein)
cat("max |logFC - published|:", max(abs(fit$coef[,1]-tt$logFC[i])), " max |P - published|:", max(abs(fit$p.value[,1]-tt$P.Value[i])),"\n")
t <- fit$t[,1]; miss <- rowSums(is.na(n))>0
cat("t: median", median(t), " share > 0", mean(t>0), "; complete proteins only: median", median(t[!miss]), "share > 0", mean(t[!miss]>0),
    "; with missing: median", median(t[miss]), "share > 0", mean(t[miss]>0), "\n")
cat("df.total range", range(fit$df.total), "\n"); print(round(quantile(t,c(.001,.01,.25,.5,.75,.99,.999)),2)); print(round(qt(c(.001,.01,.25,.5,.75,.99,.999),median(fit$df.total)),2))
cat("\nPCA\n")
bc <- removeBatchEffect(imp,batch=b,design=model.matrix(~g))
for(nm in c("raw","corrected")){x <- if(nm=="raw") imp else bc; p <- prcomp(t(x)); ve <- 100*p$sdev^2/sum(p$sdev^2)
 cat(nm,"\n"); for(k in 1:4) cat(sprintf(" PC%d %.1f%%  R2 group %.3f  R2 batch %.3f\n",k,ve[k],summary(lm(p$x[,k]~g))$r.squared,summary(lm(p$x[,k]~b))$r.squared))}
D <- as.matrix(dist(t(bc))); s <- D[upper.tri(D)]; same <- outer(g,g,"==")[upper.tri(D)]
cat("mean distance within group", mean(s[same]), " between", mean(s[!same]), "\n")
R <- residuals(lm(t(imp)~g+b)); cat("residual SS by sample (share):\n"); print(round(rowSums(R^2)/sum(R^2),3))
cat("\nRelabelled groups, balanced inside each batch: 2 of 4 per batch; 18 distinct splits\n")
z <- combn(4,2); B1 <- which(b=="B1"); B2 <- which(b=="B2"); seen <- c()
for(a in 1:6) for(c2 in 1:6){h <- rep("Sham",8); h[B1[z[,a]]] <- "ACT"; h[B2[z[,c2]]] <- "ACT"
 key <- paste(h,collapse=""); inv <- paste(ifelse(h=="ACT","Sham","ACT"),collapse=""); if(inv%in%seen||key%in%seen) next; seen <- c(seen,key)
 hh <- factor(h,levels=c("Sham","ACT")); ff <- fitp(imp,hh); P <- ff$p.value[,1]; L <- ff$coef[,1]; sel <- P<.01&abs(L)>.5
 x <- removeBatchEffect(imp,batch=b,design=model.matrix(~hh))[sel,,drop=FALSE]; zz <- t(scale(t(x)))
 s <- sign(L[sel]); sc1 <- colMeans(zz*s); gap <- min(sc1[hh=="ACT"])-max(sc1[hh=="Sham"])
 cat(sprintf("%-28s p<0.01 %3d  calls %3d (up %3d) heatmap signed z-score gap %.2f%s\n",paste(sc[hh=="ACT"],collapse=","),sum(P<.01),sum(sel),sum(sel&L>0),gap,ifelse(identical(as.character(g),h)||identical(as.character(g),ifelse(h=="ACT","Sham","ACT"))," <- REAL","")))
 if(length(out)&&key!=paste(g,collapse="")&&inv!=paste(g,collapse="")) saveRDS(list(x=x,h=h),file.path(out,paste0("perm_",a,c2,".rds")))}
cat("\nplotMD method arguments and highlight arguments (limma", as.character(packageVersion("limma")),")\n")
print(args(getS3method("plotMD","MArrayLM"))); print(args(plotWithHighlights))
if(length(out)){palette(c("#3399FF","#CC0000","#66A61E")); st <- tt$status[i]
 png(file.path(out,"md_compare.png"),1200,500); par(mfrow=c(1,2))
 plotMD(fit,coef=1,status=st,values=c("Up","Down"),col=c("#CC0000","#3399FF"),main="as in the repository (col)")
 plotMD(fit,coef=1,status=st,values=c("Up","Down"),hl.col=c("#CC0000","#3399FF"),main="hl.col"); invisible(dev.off())}
