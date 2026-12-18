# GSEA/ORA checks: duplicates, ties, seeds, backend, ORA background. Run: Rscript check_gsea.R <repo copy>
# Needs org.Mm.eg.db 3.22.0; KEGG needs network. Serial backend, about 10 min. Writes nothing.
suppressPackageStartupMessages({library(clusterProfiler); library(org.Mm.eg.db); library(dplyr); library(BiocParallel)})
setwd(commandArgs(TRUE)[1]); register(SerialParam())
tt <- read.csv("results/ACT_vs_Sham_limma_all.csv"); tt$SYMBOL[is.na(tt$SYMBOL)] <- ""
kt <- suppressWarnings(bitr(unique(tt$SYMBOL[tt$SYMBOL!=""]),"SYMBOL","ENTREZID",org.Mm.eg.db))
j <- inner_join(tt,kt,by="SYMBOL"); te <- j %>% group_by(ENTREZID) %>% slice_min(P.Value,n=1,with_ties=FALSE) %>% ungroup()
cat("rows",nrow(tt),"blank symbol",sum(tt$SYMBOL==""),"unique symbols",n_distinct(tt$SYMBOL[tt$SYMBOL!=""]),"unmapped symbols",n_distinct(tt$SYMBOL[tt$SYMBOL!=""])-n_distinct(kt$SYMBOL),"proteins mapped",nrow(j),"genes ranked",nrow(te),"\n")
un <- tt[tt$SYMBOL!=""&!tt$SYMBOL%in%kt$SYMBOL,]; cat("unmapped proteins",nrow(un),"; DE among them:",paste(un$SYMBOL[un$status!="NS"],collapse=","),"\n")
al <- suppressWarnings(bitr(unique(un$SYMBOL),"ALIAS","ENTREZID",org.Mm.eg.db)); cat("unmapped symbols recoverable as ALIAS",n_distinct(al$ALIAS),"of",n_distinct(un$SYMBOL),"\n")
dg <- j %>% group_by(ENTREZID) %>% filter(n()>1); cat("genes with >1 protein",n_distinct(dg$ENTREZID),"; with opposite logFC signs",dg%>%summarise(o=n_distinct(sign(logFC))>1)%>%pull(o)%>%sum(),"\n")
gl <- with(te,setNames(sign(logFC)*-log10(P.Value),ENTREZID)); gl <- sort(gl,decreasing=TRUE); cat("ties",sum(duplicated(gl)),"positive",sum(gl>0),"negative",sum(gl<0),"\n")
cat("gseGO seed default:",deparse(formals(gseGO)$seed)," gseKEGG:",deparse(formals(gseKEGG)$seed),"\n")
print(body(getFromNamespace("GSEA_fgsea","DOSE")))
go <- function(s,g=gl,...){set.seed(s);suppressMessages(suppressWarnings(gseGO(g,ont="ALL",OrgDb=org.Mm.eg.db,keyType="ENTREZID",minGSSize=10,maxGSSize=500,pvalueCutoff=.05,eps=0,verbose=FALSE,...)))}
c0 <- read.csv("results/gsea_GO.csv")$ID; ids <- lapply(c(42,1:8),function(s) go(s)$ID); cat("GO serial seed42 identical to committed:",setequal(ids[[1]],c0),"; n by seed 42,1..8:",lengths(ids),"; in all:",length(Reduce(intersect,ids)),"\n")
register(MulticoreParam(2)); cat("GO multicore(2) seed42 same set:",setequal(go(42)$ID,c0),"\n"); register(SerialParam())
ft <- with(te,setNames(sign(logFC)*-log10(P.Value),ENTREZID)); lf <- sort(with(te,setNames(logFC,ENTREZID)),decreasing=TRUE); q <- go(42,lf)$ID; cat("GO ranked by logFC (CLAUDE.md):",length(q),"shared with committed",length(intersect(q,c0)),"\n")
md <- j%>%group_by(ENTREZID)%>%slice_max(AveExpr,n=1,with_ties=FALSE)%>%ungroup(); q <- go(42,sort(with(md,setNames(sign(logFC)*-log10(P.Value),ENTREZID)),decreasing=TRUE))$ID; cat("GO, duplicates by max AveExpr:",length(q),"shared",length(intersect(q,c0)),"\n")
k0 <- read.csv("results/gsea_KEGG.csv")$ID; k <- lapply(c(42,1:15),function(s){set.seed(s);suppressMessages(suppressWarnings(gseKEGG(gl,organism="mmu",keyType="ncbi-geneid",minGSSize=10,maxGSSize=500,pvalueCutoff=.05,eps=0,verbose=FALSE)))$ID}); cat("KEGG n by seed 42,1..15:",lengths(k),"; seed 42 set = committed:",setequal(k[[1]],k0),"; in all:",length(Reduce(intersect,k)),"\n")
for(u in c("Up","Down")){e <- enrichGO(te$ENTREZID[te$status==u],org.Mm.eg.db,ont="BP",universe=te$ENTREZID,pvalueCutoff=1,qvalueCutoff=1); d <- as.data.frame(e); cat("ORA",u,"mapped DE",sum(te$status==u),"terms tested",nrow(d),"min p.adjust",min(d$p.adjust),"bg",d$BgRatio[1],"\n")}
z <- tryCatch(compareCluster(list(up=character(0),down=character(0)),fun="enrichGO",OrgDb=org.Mm.eg.db,ont="BP",universe=te$ENTREZID),error=function(e) paste("ERROR",conditionMessage(e))); cat("ORA with two empty sets:",if(is.character(z))z else class(z),"\n")
