# SYMBOL to Entrez loss and rescue
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: 154 symbols fail, 123 rescued by alias
suppressPackageStartupMessages({library(org.Mm.eg.db);library(AnnotationDbi)})
p<-read.csv("proteomics/data/processed.csv",check.names=FALSE)
a<-read.csv("proteomics/results/ACT_vs_Sham_limma_all.csv"); d<-read.csv("proteomics/results/ACT_vs_Sham_limma_DE.csv")
s<-ifelse(is.na(a$SYMBOL),"",a$SYMBOL); cat("tested",nrow(a),"empty",sum(s==""),"\n")
u<-unique(s[s!=""]); cur<-keys(org.Mm.eg.db,"SYMBOL"); ok<-u%in%cur
cat("unique symbols",length(u),"map",sum(ok),"fail",sum(!ok),"rows failing",sum(s!=""&!s%in%cur),"\n")
al<-suppressMessages(AnnotationDbi::select(org.Mm.eg.db,u[!ok],"SYMBOL","ALIAS")); al<-al[!is.na(al$SYMBOL),]
n<-table(al$ALIAS); cat("rescuable by unique alias",sum(n==1),"ambiguous",sum(n>1),"\n")
up<-suppressMessages(AnnotationDbi::select(org.Mm.eg.db,unique(a$Protein),c("SYMBOL","ENTREZID"),"UNIPROT")); up<-up[!is.na(up$SYMBOL),]
cat("proteins mapping by accession",length(unique(up$UNIPROT)),"; unmapped-by-symbol rescued by accession",length(intersect(a$Protein[!s%in%cur],up$UNIPROT)),"\n")
nofix<-a[!s%in%cur,]; nofix$alias<-al$SYMBOL[match(nofix$SYMBOL,al$ALIAS)]
print(nofix[order(nofix$P.Value),c("Protein","SYMBOL","alias","logFC","P.Value","status")][1:25,],row.names=FALSE)
print(nofix[nofix$status!="NS",c("Protein","SYMBOL","alias")])
# symbol class of the lost
x<-nofix[!is.na(nofix$alias),]; cat("examples",head(paste(x$SYMBOL,x$alias,sep=">"),60),"\n")
# disagreement symbol vs accession
m<-merge(a[s!=""&s%in%cur,c("Protein","SYMBOL")],up,by.x="Protein",by.y="UNIPROT"); one<-tapply(m$SYMBOL.x==m$SYMBOL.y,m$Protein,any); cat("symbol disagrees with accession",sum(!one),"of",length(one),"\n")
print(head(m[m$Protein%in%names(one)[!one],],20))
# duplicates
k<-a[s!=""&s%in%cur,]; dd<-k[k$SYMBOL%in%k$SYMBOL[duplicated(k$SYMBOL)],]; cat("dup rows",nrow(dd),"symbols",length(unique(dd$SYMBOL)),"\n")
sp<-tapply(dd$logFC,dd$SYMBOL,function(v)min(v)<0&max(v)>0); cat("dup symbols with opposite signs",sum(sp),"\n")
print(dd[dd$status!="NS",c("Protein","SYMBOL","logFC","P.Value")]); 
# ID sets size
map<-mapIds(org.Mm.eg.db,keys=k$SYMBOL,"ENTREZID","SYMBOL"); cat("genes ranked",length(unique(map)),"\n")
mt<-a[grepl("^(mt-|MT-|Mt|ND|COX|ATP)",a$SYMBOL)&!s%in%cur,c("Protein","SYMBOL","protein_name")];print(mt)
