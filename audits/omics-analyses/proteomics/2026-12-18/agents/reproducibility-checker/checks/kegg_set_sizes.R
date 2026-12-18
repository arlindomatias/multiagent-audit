# KEGG set sizes today against results/gsea_KEGG.csv (needs org.Mm.eg.db and internet; and curl; prints only).
# Run from the repository root:  Rscript audit/2026-12-18/agents/reproducibility-checker/checks/kegg_set_sizes.R
# Optional argument: a saved copy of https://rest.kegg.jp/link/mmu/pathway (use it when offline).
# Expected on 2026-12-18 with org.Mm.eg.db 3.24.4: 294 pathways, same as committed; sizes equal or 1 smaller.
suppressPackageStartupMessages({library(org.Mm.eg.db);library(AnnotationDbi)})
tt<-read.csv("results/ACT_vs_Sham_limma_all.csv");s<-unique(tt$SYMBOL[!is.na(tt$SYMBOL)&tt$SYMBOL!=""])
k<-unique(na.omit(AnnotationDbi::select(org.Mm.eg.db,s,"ENTREZID","SYMBOL")$ENTREZID))
f<-commandArgs(TRUE)[1]; if (is.na(f)) {f<-tempfile();stopifnot(system2("curl",c("-sf","-m","60","-o",f,"https://rest.kegg.jp/link/mmu/pathway"))==0)}
l<-read.delim(f,header=FALSE)
l$g<-sub("mmu:","",l$V2);l$p<-sub("path:","",l$V1);n<-table(l$p[l$g %in% k]);g<-read.csv("results/gsea_KEGG.csv")
cat("genes",length(k),"pathways 10-500 today",sum(n>=10&n<=500),"committed m",round(g$p.adjust[1]/g$pvalue[1]),"\n")
print(data.frame(ID=g$ID,committed=g$setSize,today=as.integer(n[g$ID])))
