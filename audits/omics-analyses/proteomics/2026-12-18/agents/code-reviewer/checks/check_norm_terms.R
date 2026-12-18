# Which headline terms and DE calls survive when sample medians come from proteins detected in all 8 samples?
# Run: Rscript check_norm_terms.R <repo copy>  (seed 42, serial, KEGG needs network, writes nothing). About 2 min.
# Expected: committed NES/padj next to the alternative NES/padj for the terms of the report and README.
suppressPackageStartupMessages({library(limma); library(clusterProfiler); library(org.Mm.eg.db); library(dplyr); library(BiocParallel)})
register(SerialParam()); setwd(commandArgs(TRUE)[1]); raw <- read.csv("data/processed.csv",check.names=FALSE)
sc <- grep("^(Sham|ACT)_",names(raw),value=TRUE); x <- as.matrix(raw[sc]); rownames(x) <- raw$Protein; x[x==0] <- NA; l <- log2(x)
g <- factor(sub("_.*","",sc),levels=c("Sham","ACT")); b <- factor(as.integer(sub(".*_","",sc))<=2,levels=c(TRUE,FALSE))
l <- l[rowSums(!is.na(l[,g=="Sham"]))>=3|rowSums(!is.na(l[,g=="ACT"]))>=3,]; cc <- rowSums(is.na(l))==0
d <- apply(l[cc,],2,median); m <- sweep(l,2,d-median(d)); set.seed(42)
for(j in 1:8){i<-is.na(m[,j]);u<-mean(m[,j],na.rm=TRUE);s<-sd(m[,j],na.rm=TRUE);m[i,j]<-rnorm(sum(i),u-1.8*s,.3*s)}
t <- topTable(eBayes(lmFit(m,model.matrix(~g+b)),trend=TRUE),coef="gACT",number=Inf,sort.by="none"); t$Protein <- rownames(t)
t$SYMBOL <- raw$`Gene names`[match(t$Protein,raw$Protein)]
co <- read.csv("results/ACT_vs_Sham_limma_DE.csv"); q <- t[match(co$Protein,t$Protein),]; k <- q$P.Value<.01&abs(q$logFC)>.5&sign(q$logFC)==sign(co$logFC)
cat("published calls kept: up",sum(k&co$status=="Up"),"of 29, down",sum(k&co$status=="Down"),"of 9; robust ones kept",sum(k&co$robust_noimp),"of 20\n")
kt <- suppressWarnings(bitr(unique(t$SYMBOL[t$SYMBOL!=""]),"SYMBOL","ENTREZID",org.Mm.eg.db))
e <- inner_join(t,kt,by="SYMBOL")%>%group_by(ENTREZID)%>%slice_min(P.Value,n=1,with_ties=FALSE)%>%ungroup(); s <- sort(with(e,setNames(sign(logFC)*-log10(P.Value),ENTREZID)),decreasing=TRUE)
set.seed(42); r <- as.data.frame(suppressMessages(suppressWarnings(gseGO(s,ont="ALL",OrgDb=org.Mm.eg.db,keyType="ENTREZID",minGSSize=10,maxGSSize=500,pvalueCutoff=1,eps=0,verbose=FALSE))))
o <- read.csv("results/gsea_GO.csv"); top <- rbind(head(o[o$NES>0,],10),head(o[o$NES<0,],10)); z <- r[match(top$ID,r$ID),]
print(data.frame(Term=substr(top$Description,1,45),NES=top$NES,padj=top$p.adjust,alt_NES=z$NES,alt_padj=z$p.adjust),digits=2,row.names=FALSE)
a <- r[match(o$ID,r$ID),]; ok <- !is.na(a$p.adjust)&a$p.adjust<.05&sign(a$NES)==sign(o$NES); cat("kept: up",sum(ok&o$NES>0),"of",sum(o$NES>0)," down",sum(ok&o$NES<0),"of",sum(o$NES<0),"; opposite sign and significant",sum(a$p.adjust<.05&sign(a$NES)!=sign(o$NES),na.rm=TRUE),"\n")
set.seed(42); y <- as.data.frame(suppressMessages(suppressWarnings(gseKEGG(s,organism="mmu",keyType="ncbi-geneid",minGSSize=10,maxGSSize=500,pvalueCutoff=1,eps=0,verbose=FALSE)))); p <- read.csv("results/gsea_KEGG.csv"); w <- y[match(p$ID,y$ID),]
print(data.frame(KEGG=substr(p$Description,1,45),NES=p$NES,padj=p$p.adjust,alt_NES=w$NES,alt_padj=w$p.adjust),digits=2,row.names=FALSE); cat("KEGG significant, alternative: up",sum(y$p.adjust<.05&y$NES>0),"down",sum(y$p.adjust<.05&y$NES<0),"\n")
