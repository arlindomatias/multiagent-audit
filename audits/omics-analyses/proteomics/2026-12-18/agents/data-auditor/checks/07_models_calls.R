# Alternative block models; list of the 38 calls
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: 18 of 38 calls with an imputed value
suppressPackageStartupMessages(library(limma)); options(width=200,digits=3)
load("work.RData"); cp<-complete.cases(No); rp<-factor(c(1:4,1:4)); q<-colSums(is.na(L))[1:8]
mods<-list(none=model.matrix(~grp),pair=model.matrix(~grp+b),replicate_block=model.matrix(~grp+rp),missing_count=model.matrix(~grp+scale(q)))
for(n in names(mods))for(m in c("imputed","complete")){M<-if(m=="imputed")I else No[cp,];f<-eBayes(lmFit(M,mods[[n]]),trend=TRUE);p<-f$p.value[,2];cat(n,m,"s2",round(mean(f$sigma^2),3),"resid df",f$df.residual[1],"P<.01&fc",sum(p<.01&abs(f$coef[,2])>.5),"P<.05",sum(p<.05),"FDR<.05",sum(p.adjust(p,"BH")<.05),"\n")}
cat("r(group,missing)",cor(as.numeric(grp),q),"\n")
# same replicate number more similar across groups within pair? 12 samples
X<-sweep(L,2,apply(L[complete.cases(L),],2,median)); X<-X[complete.cases(X),]; s<-sub(".*_","",colnames(X));gr<-sub("_.*","",colnames(X)); e<-X; for(k in unique(gr))e[,gr==k]<-e[,gr==k]-rowMeans(e[,gr==k]); R<-cor(e); u<-upper.tri(R); samep<-outer(s,s,function(a,b)(a<=2)==(b<=2)); sg<-outer(gr,gr,"=="); sr<-outer(s,s,"==")
cat("group-centred correlation, different groups: same replicate",mean(R[u&!sg&sr])," same pair diff replicate",mean(R[u&!sg&!sr&samep])," other pair",mean(R[u&!sg&!samep]),"\n"); print(round(R,2))
de<-a$status!="NS"; w<-rowSums(is.na(F)); print(data.frame(Prot=a$Protein,sym=s8,fc=a$logFC,P=a$P.Value,mS=4-vg[,1],mA=4-vg[,2],noimpP=a$noimp_P.Value,rob=a$robust_noimp)[de,][order(a$logFC[de]),],row.names=FALSE)
cat("DE by imputed and robust\n");print(table(imputed=w[de]>0,robust=a$robust_noimp[de])); cat("no noimp estimate, whole table",sum(is.na(a$noimp_logFC)),"\n")
o<-is.na(F); cat("missing cells share in MW? mean raw log2 median of missing vs complete rows",median(rowMeans(F,na.rm=TRUE)[w>0]),median(rowMeans(F)[w==0]),"\n")
sh<-sapply(1:8,function(j){g<-grp[j];oth<-which(grp==g&b==b[j]&seq_len(8)!=j);m<-o[,j];mean(m&!o[,oth])/mean(m)});names(sh)<-colnames(F);cat("share of missing observed in pair-mate\n");print(round(sh,2))
