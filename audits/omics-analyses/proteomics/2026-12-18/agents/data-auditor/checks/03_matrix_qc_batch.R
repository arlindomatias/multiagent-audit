# Missingness, correlation, PCA, imputation (the last loop stops with a combn error; redone in 04). Writes work.RData
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: reproduces logFC, max diff 5e-15; 1604 of 5200 tested proteins have an imputed value
suppressPackageStartupMessages({library(limma);library(org.Mm.eg.db);library(AnnotationDbi)}); options(width=220,digits=3)
t1<-read.csv("Table_S1.csv",check.names=FALSE); X<-as.matrix(t1[,7:18]); storage.mode(X)<-"double"
colnames(X)<-c(paste0("Sham_",1:4),paste0("ACT_",1:4),paste0("ACTMn_",1:4)); rownames(X)<-t1$Protein
sym<-sub("[; ].*","",t1$`Gene names`); X[X==0]<-NA; L<-log2(X)
g<-sub("_.*","",colnames(L)); pr<-ifelse(as.integer(sub(".*_","",colnames(L)))<=2,"B1","B2")
miss<-colSums(is.na(L)); comp<-L[complete.cases(L),]
cat("== per sample\n"); print(data.frame(miss,median=apply(L,2,median,na.rm=T),median_complete=apply(comp,2,median),sd=apply(L,2,sd,na.rm=T),q01=apply(L,2,quantile,.01,na.rm=T),top10share=apply(X,2,function(v)sum(sort(v,decreasing=T)[1:10])/sum(v,na.rm=T)),sumiBAQ=colSums(X,na.rm=T)/1e9))
cat("complete",nrow(comp),"\n== pearson (pairwise)\n"); R<-cor(L,use="pairwise"); print(round(R,3))
cat("== mean r to others\n"); print(round((rowSums(R)-1)/11,3))
N<-sweep(L,2,apply(L,2,median,na.rm=T))
print(round(cor(N[complete.cases(N),],method="spearman"),3))
h<-hclust(as.dist(1-R)); cat("order",colnames(L)[h$order],"\n"); print(h$merge)
D<-sapply(1:12,function(i)sapply(1:12,function(j)sd(N[,i]-N[,j],na.rm=T)));dimnames(D)<-list(colnames(L),colnames(L));cat("== sd of pairwise log ratios\n");print(round(D,2))
# 8-sample pipeline
set.seed(42); L8<-L[,1:8]; grp<-factor(g[1:8],levels=c("Sham","ACT")); b<-factor(pr[1:8])
vg<-sapply(levels(grp),function(k)rowSums(!is.na(L8[,grp==k]))); keep<-apply(vg>=3,1,any); F<-L8[keep,]; vg<-vg[keep,]; s8<-sym[keep]
med<-apply(F,2,median,na.rm=T); No<-sweep(F,2,med-median(med)); I<-No
for(j in 1:8){m<-is.na(I[,j]);I[m,j]<-rnorm(sum(m),mean(No[,j],na.rm=T)-1.8*sd(No[,j],na.rm=T),.3*sd(No[,j],na.rm=T))}
a<-read.csv("proteomics/results/ACT_vs_Sham_limma_all.csv"); a<-a[match(rownames(I),a$Protein),]
d<-model.matrix(~0+grp+b); fit<-eBayes(contrasts.fit(lmFit(I,d),c(-1,1,0)),trend=TRUE); cat("reproduces logFC max diff",max(abs(fit$coef[,1]-a$logFC)),"\n")
save(L,X,sym,I,No,F,vg,s8,grp,b,a,file="work.RData")
cat("== imputed after filter per sample\n"); print(colSums(is.na(F)))
w<-rowSums(is.na(F)); cat("tested with >=1 imputed",sum(w>0),"of",nrow(F),"; Sham",sum(vg[,1]<4),"ACT",sum(vg[,2]<4),"; imputed cells",sum(is.na(F)),"Sham",sum(is.na(F[,1:4])),"ACT",sum(is.na(F[,5:8])),"\n")
print(table(nSham=vg[,1],nACT=vg[,2]))
de<-a$status!="NS"; cat("DE with imputed",sum(w[de]>0),"of",sum(de),"; >=2",sum(w[de]>=2),"; by status\n"); print(table(a$status[de],imputed=w[de])); print(table(a$status[de],sh_miss=4-vg[de,1],act_miss=4-vg[de,2]))
cat("imputed cells in DE: B1",sum(is.na(F[de,c(1,2,5,6)])),"B2",sum(is.na(F[de,c(3,4,7,8)])),"\n")
cat("enrichment of P<.01 among imputed: ");print(table(imp=w>0,p=a$P.Value<.01))
# MNAR
mean_b2<-rowMeans(L8[,c(3,4,7,8)],na.rm=T); q<-cut(mean_b2,quantile(mean_b2,0:10/10,na.rm=T),include.lowest=T,labels=1:10)
cat("== fraction missing by decile of B2 intensity\n"); print(round(apply(is.na(L8),2,function(v)tapply(v,q,mean)),3))
# matched imputation vs expected: for missing in B1 but observed in all B2, distance between imputed value and normalised B2 mean
Nb<-No; b2m<-rowMeans(No[,c(3,4,7,8)]); for(j in c(1,2,5,6)){m<-is.na(F[,j])&!is.na(b2m); cat(colnames(F)[j],"missing",sum(m)," median(B2 mean) of them",median(b2m[m])," imputed median",median(I[m,j])," shift imposed",median(I[m,j]-b2m[m]),"\n")}
# PCA before/after batch with associations
bc<-removeBatchEffect(I,batch=b,design=model.matrix(~grp)); cp<-complete.cases(No)
for(nm in c("imputed","bc","complete")){M<-switch(nm,imputed=I,bc=bc,complete=No[cp,]);p<-prcomp(t(M));cat("==PCA",nm,nrow(M),round(100*p$sdev^2/sum(p$sdev^2),1)[1:5],"\n");print(round(p$x[,1:4],1));cat("R2 group",round(apply(p$x[,1:4],2,function(v)summary(lm(v~grp))$r.sq),2)," R2 pair",round(apply(p$x[,1:4],2,function(v)summary(lm(v~b))$r.sq),2)," r miss",round(cor(p$x[,1:4],miss[1:8]),2),"\n")}
# pairings: all 3 balanced alternative 2v2 splits: gain in df-adjusted residual variance for complete cases
C<-No[cp,]; res<-NULL
for(i in combn(4,2,simplify=F))for(j in combn(4,2,simplify=F)){if(!1%in%i)next; bb<-c(1:4%in%i,1:4%in%j);f<-lmFit(C,model.matrix(~grp+bb));f0<-lmFit(C,model.matrix(~grp));res<-rbind(res,data.frame(sham=paste(i,collapse=""),act=paste(j,collapse=""),s2=mean(f$sigma^2),s2_nobatch=mean(f0$sigma^2)))}
print(res[order(res$s2),])
for(Z in list(I)){res<-NULL;for(i in combn(4,2,simplify=F))for(j in combn(4,2,simplify=F)){if(!1%in%i)next; bb<-c(1:4%in%i,1:4%in%j);f<-lmFit(Z,model.matrix(~grp+bb));res<-rbind(res,data.frame(sham=paste(i,collapse=""),act=paste(j,collapse=""),s2=mean(f$sigma^2)))};cat("imputed matrix\n");print(res[order(res$s2),])}
