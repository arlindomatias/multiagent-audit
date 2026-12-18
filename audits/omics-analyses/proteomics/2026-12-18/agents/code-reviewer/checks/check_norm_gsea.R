# Effect of the normalisation reference and imputation seed on GSEA. Run: Rscript check_norm_gsea.R <repo copy>
# The pipeline takes each sample's median over ITS OWN detected proteins; here the same shift is also computed
# from proteins detected in all 8 samples. Seed 42, serial backend, writes nothing. limma 3.66.0.
# Expected first line: published variant = 104 GO (79 up / 25 down), 38 DE calls.
suppressPackageStartupMessages({library(limma); library(clusterProfiler); library(org.Mm.eg.db); library(dplyr); library(BiocParallel)})
register(SerialParam()); setwd(commandArgs(TRUE)[1]); raw <- read.csv("data/processed.csv",check.names=FALSE)
sc <- grep("^(Sham|ACT)_",names(raw),value=TRUE); x <- as.matrix(raw[sc]); rownames(x) <- raw$Protein; x[x==0] <- NA; l <- log2(x)
g <- factor(sub("_.*","",sc),levels=c("Sham","ACT")); b <- factor(as.integer(sub(".*_","",sc))<=2,levels=c(TRUE,FALSE))
k <- rowSums(!is.na(l[,g=="Sham"]))>=3|rowSums(!is.na(l[,g=="ACT"]))>=3; l <- l[k,]; cc <- rowSums(is.na(l))==0
imp <- function(m){for(j in seq_len(ncol(m))){i<-is.na(m[,j]);u<-mean(m[,j],na.rm=TRUE);s<-sd(m[,j],na.rm=TRUE);m[i,j]<-rnorm(sum(i),u-1.8*s,.3*s)};m}
norm <- function(ref){d<-apply(l[ref,],2,median,na.rm=TRUE); sweep(l,2,d-median(d))}
D <- model.matrix(~g+b); sym <- sub(";.*","",raw$`Gene names`[match(rownames(l),raw$Protein)]); kt <- suppressWarnings(bitr(unique(sym[sym!=""]),"SYMBOL","ENTREZID",org.Mm.eg.db))
run <- function(m,lab,sel=rep(TRUE,nrow(m))){ t <- topTable(eBayes(lmFit(m[sel,],D),trend=TRUE),coef="gACT",number=Inf,sort.by="none"); t$SYMBOL <- sym[sel]
 e <- inner_join(t,kt,by="SYMBOL")%>%group_by(ENTREZID)%>%slice_min(P.Value,n=1,with_ties=FALSE)%>%ungroup(); s <- sort(with(e,setNames(sign(logFC)*-log10(P.Value),ENTREZID)),decreasing=TRUE)
 set.seed(42); r <- as.data.frame(suppressMessages(suppressWarnings(gseGO(s,ont="ALL",OrgDb=org.Mm.eg.db,keyType="ENTREZID",minGSSize=10,maxGSSize=500,pvalueCutoff=.05,eps=0,verbose=FALSE))))
 cat(sprintf("%-34s DE %d up/%d down; median logFC %.3f; share>0 %.2f; GO %d (%d up/%d down)",lab,sum(t$P.Value<.01&t$logFC>.5),sum(t$P.Value<.01&t$logFC< -.5),median(t$logFC),mean(t$logFC>0),nrow(r),sum(r$NES>0),sum(r$NES<0))); if(exists("ref0")) cat("; shared with published same sign:",sum(paste(r$ID,r$NES>0)%in%ref0)); cat("\n"); flush(stdout()); invisible(paste(r$ID,r$NES>0)) }
n1 <- norm(rep(TRUE,nrow(l))); n2 <- norm(cc)
set.seed(42); ref0 <- run(imp(n1),"published"); set.seed(42); run(imp(n2),"complete-protein medians, imputed")
run(n1,"published norm, complete only",cc); run(n2,"complete medians, complete only",cc)
for(s in 1:4){set.seed(s); run(imp(n1),paste("published norm, imputation seed",s))}
