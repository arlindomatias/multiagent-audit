# GSEA after removing the molecular-weight trend
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: see findings DAT-001
suppressPackageStartupMessages({library(limma);library(org.Mm.eg.db);library(clusterProfiler);library(BiocParallel)}); options(width=200,digits=3); register(SerialParam())
load("work.RData"); load("sets.RData"); p<-read.csv("proteomics/data/processed.csv",check.names=FALSE); mw<-as.numeric(p[["Mol. weight [kDa]"]])[match(rownames(I),p$Protein)]; mw[mw==0]<-NA
cp<-complete.cases(No); D0<-model.matrix(~0+grp+b)
inset<-s8%in%unlist(gs[c("mito_inner_GO","oxphos","mito_matrix_GO","mitoribo_GO","cyto_ribosome_GO","RP_cyto")]); r<-function(k)cor(a$logFC[k],log10(mw[k]),use="c",method="s")
cat("rho logFC~MW all",r(TRUE),"; without mito/ribosome proteins",r(!inset),"n",sum(!inset),"; complete without",r(!inset&cp),"; observed-only (noimp) ",cor(a$noimp_logFC,log10(mw),use="c",method="s"),"\n")
by<-ifelse(mw<30,"<30",ifelse(mw<70,"30-70",">=70")); cat("median logFC by MW\n");print(tapply(a$logFC,by,median));print(tapply(a$logFC[!inset],by[!inset],median)); print(table(by,a$status)); print(table(by,up=a$P.Value<.05&a$logFC>0)); print(table(by,dn=a$P.Value<.05&a$logFC<0))
v1<-rowMeans(I[,5:6])-rowMeans(I[,1:2]);v2<-rowMeans(I[,7:8])-rowMeans(I[,3:4]); cat("pair rho",cor(v1,log10(mw),use="c",method="s"),cor(v2,log10(mw),use="c",method="s"),"\n")
Z<-No[cp,];lz<-log10(mw[cp]);B1<-c(1,2,5,6);B2<-c(3,4,7,8);st<-c()
for(i in combn(4,2,simplify=FALSE))for(j in combn(4,2,simplify=FALSE)){ac<-c(B1[i],B2[j]);st<-c(st,cor(rowMeans(Z[,ac])-rowMeans(Z[,-ac]),lz,use="c",method="s"))};cat("relabelings |rho| sorted",round(sort(abs(st),decreasing=TRUE),2),"\n")
run<-function(stat){m<-suppressMessages(bitr(unique(s8[s8!=""]),"SYMBOL","ENTREZID",org.Mm.eg.db));e<-m$ENTREZID[match(s8,m$SYMBOL)];o<-order(a$P.Value);k<-o[!is.na(e[o])&!duplicated(e[o])&!is.na(stat[o])];gl<-sort(setNames(stat[k],e[k]),decreasing=TRUE);set.seed(42);as.data.frame(gseGO(gl,ont="ALL",OrgDb=org.Mm.eg.db,keyType="ENTREZID",minGSSize=10,maxGSSize=500,pvalueCutoff=1,eps=0,verbose=FALSE,seed=TRUE))}
s0<-sign(a$logFC)*-log10(a$P.Value); ok<-!is.na(mw); s1<-rep(NA,length(s0)); s1[ok]<-s0[ok]-fitted(loess(s0[ok]~log10(mw[ok]),span=.5)); s2<-rep(NA,length(s0)); kk<-ok&!inset; fit<-loess(s0~lm,data=data.frame(s0=s0[kk],lm=log10(mw[kk])),span=.5,control=loess.control(surface="direct")); s2[ok]<-s0[ok]-predict(fit,data.frame(lm=log10(mw[ok])))
g0<-run(s0);g1<-run(s1);g2<-run(s2);gm<-run(-log10(mw)+mean(log10(mw),na.rm=TRUE))
sg<-g0$ID[g0$p.adjust<.05]; pub<-read.csv("proteomics/results/gsea_GO.csv"); cat("GO sig: published",nrow(pub),"rerun",length(sg),"; MW-residual",sum(g1$p.adjust<.05),"kept of published",sum(pub$ID%in%g1$ID[g1$p.adjust<.05]),"; residual from non-mito/ribo trend",sum(g2$p.adjust<.05),"kept",sum(pub$ID%in%g2$ID[g2$p.adjust<.05]),"\n MW alone as rank: sig",sum(gm$p.adjust<.05),"of published sig with same sign",sum(sapply(seq_len(nrow(pub)),function(i){h<-gm[gm$ID==pub$ID[i],];nrow(h)==1&&h$p.adjust<.05&&sign(h$NES)==sign(pub$NES[i])})),"\n")
T<-c("mitochondrial inner membrane","oxidative phosphorylation","cytosolic ribosome","translation at synapse","structural constituent of ribosome","G protein activity","histone binding","chromatin binding","chromatin organization","proteasome complex")
f<-function(g)g[match(T,g$Description),c("NES","p.adjust")]; print(cbind(T,f(g0),f(g1),f(g2),f(gm)),row.names=FALSE)
cat("remaining after MW (nonset trend)\n");x<-g2[g2$p.adjust<.05,];x<-x[order(x$p.adjust),];print(head(x[,c("ONTOLOGY","Description","setSize","NES","p.adjust")],25),row.names=FALSE)
