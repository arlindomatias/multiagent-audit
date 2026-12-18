# Normalisation offset, molecular-weight trend, camera, relabelling, 50 imputation seeds
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: 29 calls after re-centring; rho logFC~MW -0.32
suppressPackageStartupMessages(library(limma)); options(width=220,digits=3)
load("work.RData"); load("sets.RData"); t1<-read.csv("Table_S1.csv",check.names=FALSE)
p<-read.csv("proteomics/data/processed.csv",check.names=FALSE); mw<-suppressWarnings(as.numeric(p[["Mol. weight [kDa]"]]))[match(rownames(I),p$Protein)]
mw[mw==0]<-NA; cat("MW NA",sum(is.na(mw))," quantiles",quantile(mw,na.rm=TRUE),"\n")
cp<-complete.cases(No); Z<-No[cp,]; d<-model.matrix(~grp+b)
cat("== normalisation offset: median of complete-case proteins after pipeline centring\n");m<-apply(Z,2,median);print(round(m,2));print(summary(lm(m~grp+b))$coef)
cat("median logFC all",median(a$logFC)," complete",median(a$logFC[cp])," share logFC>0",mean(a$logFC>0),"complete",mean(a$logFC[cp]>0),"; P<.05 up/down",sum(a$P.Value<.05&a$logFC>0),sum(a$P.Value<.05&a$logFC<0),"\n")
cat("pi0/pvals: P<.05",mean(a$P.Value<.05)," complete",mean(a$P.Value[cp]<.05),"; P<.01",sum(a$P.Value<.01),"expected",nrow(a)*.01,"\n")
# renormalise on complete cases
I2<-sweep(I,2,m-median(m)); f2<-eBayes(contrasts.fit(lmFit(I2,model.matrix(~0+grp+b)),c(-1,1,0)),trend=TRUE);P2<-f2$p.value[,1];s2<-P2<.01&abs(f2$coef[,1])>.5; s1<-a$status!="NS"
cat("recentred on complete cases: calls",sum(s2)," up",sum(s2&f2$coef[,1]>0),"shared",sum(s1&s2),"median logFC",median(f2$coef[,1]),"\n")
cat("== MW bias: median (z-centred sample values) by MW bin, complete cases\n")
mz<-mw[cp]; bin<-cut(mz,c(0,12,20,30,45,70,110,200,1e4)); C<-sweep(Z,2,m); C<-C-rowMeans(C); print(table(bin)); print(round(apply(C,2,function(v)tapply(v,bin,median)),2))
lm10<-log10(mw); cat("spearman logFC vs MW: all",cor(a$logFC,lm10,use="c",method="s")," complete",cor(a$logFC[cp],lm10[cp],use="c",method="s"),"  t",cor(a$t,lm10,use="c",method="s"),"\n"); print(cor.test(a$logFC[cp],lm10[cp],method="s",exact=FALSE)$p.value)
print(round(tapply(a$logFC[cp],bin,median),2))
sl<-apply(C,2,function(v)coef(lm(v~log10(mz)))[2]); cat("per-sample MW slope\n");print(round(sl,2));print(summary(lm(sl~grp+b))$coef)
cat("MW median by set\n"); ids<-function(k)rownames(I)[s8%in%gs[[k]]]
ks<-c("mito_inner_GO","oxphos","mito_matrix_GO","cyto_ribosome_GO","RP_cyto","mitoribo_GO","chromatin_GO","nucleoplasm_GO","synapse_GO"); print(round(sapply(ks,function(k)median(mw[s8%in%gs[[k]]],na.rm=TRUE)),1))
idx<-lapply(gs[ks],function(x)which(s8%in%x)); ic<-lapply(gs[ks],function(x)which(s8[cp]%in%x)); D0<-model.matrix(~0+grp+b); ct<-c(-1,1,0)
show<-function(t,M,i,DD=D0,cc=ct){r<-camera(M,i,DD,contrast=cc,inter.gene.cor=NA,trend.var=TRUE,sort=FALSE);cat("--",t,"\n");print(r[,intersect(c("NGenes","Correlation","Direction","PValue","FDR"),names(r))])}
show("camera est.cor imputed",I,idx); show("camera est.cor complete",Z,ic)
# remove MW trend per sample (loess on deviation)
ok<-!is.na(mz); ZM<-Z[ok,]; dv<-ZM-rowMeans(ZM); for(j in 1:8)ZM[,j]<-ZM[,j]-fitted(loess(dv[,j]~log10(mz[ok]),span=.5)); im<-lapply(gs[ks],function(x)which(s8[cp][ok]%in%x)); show("MW-loess corrected complete",ZM,im)
md<-function(M,ii)sapply(ii,function(k){f<-lmFit(M,D0);median(f$coef[k,2]-f$coef[k,1])-median(f$coef[,2]-f$coef[,1])}); cat("median set logFC minus global: complete / MW corrected\n");print(round(rbind(md(Z,ic),md(ZM,im)),2))
cat("== leave-one-out: set logFC minus global median, complete\n"); o<-sapply(1:8,function(j){f<-lmFit(Z[,-j],D0[-j,]);v<-f$coef[,2]-f$coef[,1];sapply(ic,function(k)median(v[k])-median(v))});colnames(o)<-colnames(Z);print(round(o,2))
cat("pair-specific\n"); v1<-rowMeans(Z[,5:6])-rowMeans(Z[,1:2]);v2<-rowMeans(Z[,7:8])-rowMeans(Z[,3:4]);print(round(rbind(pair1=sapply(ic,function(k)median(v1[k])-median(v1)),pair2=sapply(ic,function(k)median(v2[k])-median(v2))),2))
# exact relabeling: 36 pair-preserving; set statistic
perm<-NULL;for(i in combn(4,2,simplify=FALSE)){ for(u in 1:6){}}
B1<-c(1,2,5,6);B2<-c(3,4,7,8);st<-NULL;lab<-NULL
for(i in combn(4,2,simplify=FALSE))for(j in combn(4,2,simplify=FALSE)){ac<-c(B1[i],B2[j]);v<-(rowMeans(Z[,ac])-rowMeans(Z[,-ac]));st<-rbind(st,sapply(ic,function(k)median(v[k])-median(v)));lab<-c(lab,identical(sort(ac),c(5L,6L,7L,8L))||all(sort(ac)==5:8))}
cat("pair-preserving relabelings n=",nrow(st)," two-sided p\n");print(round(sapply(seq_along(ic),function(k)mean(abs(st[,k])>=abs(st[lab,k])-1e-9)),3));print(names(ic))
# arrayWeights effect on calls
w<-arrayWeights(I,D0); f<-eBayes(contrasts.fit(lmFit(I,D0,weights=w),ct),trend=TRUE); s3<-f$p.value[,1]<.01&abs(f$coef[,1])>.5; cat("arrayWeights",round(w,2)," calls",sum(s3),"shared",sum(s3&s1)," minFDR",min(p.adjust(f$p.value[,1],"BH")),"\n")
show("camera with complete + arrayWeights",Z,ic)
# seeds
set.seed(1); cnt<-matrix(0,nrow(I),1);n<-c();ov<-c();for(s in 1:50){J<-No;for(j in 1:8){q<-is.na(J[,j]);J[q,j]<-rnorm(sum(q),mean(No[,j],na.rm=TRUE)-1.8*sd(No[,j],na.rm=TRUE),.3*sd(No[,j],na.rm=TRUE))};f<-eBayes(contrasts.fit(lmFit(J,D0),ct),trend=TRUE);z<-f$p.value[,1]<.01&abs(f$coef[,1])>.5;cnt<-cnt+z;n<-c(n,sum(z));ov<-c(ov,sum(z&s1))}
cat("50 seeds: calls",range(n),"overlap with published",range(ov)," published called in >=90%:",sum(cnt[s1]>=45),"of 38; <50%:",sum(cnt[s1]<25),"\n")
# MW filter on imputation: raw sizes
