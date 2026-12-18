# Alternative pairings, per-sample variance, marker scores
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: 12|12 pairing has the lowest residual variance
suppressPackageStartupMessages({library(limma);library(org.Mm.eg.db);library(AnnotationDbi)}); options(width=220,digits=3)
load("work.RData"); cp<-complete.cases(No); s1<-c("12","13","14")
splits<-function(M,w=NULL){r<-NULL;f0<-lmFit(M,model.matrix(~grp));for(i in combn(4,2,simplify=FALSE))for(j in combn(4,2,simplify=FALSE)){if(!1%in%i)next;bb<-c(1:4%in%i,1:4%in%j);f<-lmFit(M,model.matrix(~grp+bb));e<-eBayes(f,trend=TRUE);r<-rbind(r,data.frame(sham=paste(i,collapse=""),act=paste(j,collapse=""),s2=mean(f$sigma^2),s2_0=mean(f0$sigma^2),p01_batch=sum(e$p.value[,3]<.01),fdr_batch=sum(p.adjust(e$p.value[,3],"BH")<.05),p01_grp=sum(e$p.value[,2]<.01)))};r[order(r$s2),]}
cat("complete cases\n");print(splits(No[cp,]),row.names=FALSE);cat("imputed\n");print(splits(I),row.names=FALSE)
cat("== residual variance by sample, model group+pair (complete & imputed) and arrayWeights\n")
for(n in c("complete","imputed")){M<-if(n=="complete")No[cp,]else I;d<-model.matrix(~grp+b);f<-lmFit(M,d);r<-residuals(f,M);cat(n,"resid var",round(colMeans(r^2)*8/5,3),"\n   arrayWeights",round(arrayWeights(M,d),2)," w/o batch",round(arrayWeights(M,model.matrix(~grp)),2),"\n")
 dd<-function(i,j)var(M[,i]-M[,j])/2; cat("  within-pair var: Sham12",dd(1,2),"Sham34",dd(3,4),"ACT12",dd(5,6),"ACT34",dd(7,8),"\n")}
# PCA on just scale: which samples drive
# logFC consistency across pairs
f1<-rowMeans(No[cp,5:6])-rowMeans(No[cp,1:2]); f2<-rowMeans(No[cp,7:8])-rowMeans(No[cp,3:4]); cat("logFC pair1 vs pair2 complete r",cor(f1,f2)," spearman",cor(f1,f2,method="s")," sd",sd(f1),sd(f2),"\n")
f1<-rowMeans(I[,5:6])-rowMeans(I[,1:2]); f2<-rowMeans(I[,7:8])-rowMeans(I[,3:4]);cat("imputed r",cor(f1,f2),"\n")
de<-a$status!="NS";cat("DE with same sign in both pairs and |fc|>.5 both",sum(sign(f1[de])==sign(f2[de])),sum(sign(f1[de])==sign(f2[de])&abs(f1[de])>.5&abs(f2[de])>.5),"of",sum(de),"\n")
## gene sets
s2e<-function(go)unique(AnnotationDbi::select(org.Mm.eg.db,go,"SYMBOL","GOALL")$SYMBOL)
gs<-suppressMessages(list(mito_inner_GO=s2e("GO:0005743"),mito_matrix_GO=s2e("GO:0005759"),cyto_ribosome_GO=s2e("GO:0022626"),mitoribo_GO=s2e("GO:0005761"),synapse_GO=s2e("GO:0045202"),chromatin_GO=s2e("GO:0000785"),nucleoplasm_GO=s2e("GO:0005654"),ER_memb_GO=s2e("GO:0005789"),proteasome_GO=s2e("GO:0000502"),cytosol_GO=s2e("GO:0005829"),membrane_GO=s2e("GO:0016020")))
al<-unique(sym)
gs$oxphos<-grep("^(Nduf[abcsv]|Sdh[abcd]$|Uqcr|Cyc1$|Cox[4-8]|Atp5|mt-|MT-|ND[1-6]$|COX[1-3]$)",al,value=TRUE)
gs$RP_cyto<-setdiff(grep("^Rp[ls](p[0-2]|a|[0-9]+[axlxy]?)$",al,value=TRUE),NA); gs$histone<-grep("^(Hist|H[1234]f|H2a|H2b|H1f|H3)",al,value=TRUE)
gs$hemoglobin<-grep("^Hb[ab]|^Hbb|^Hba",al,value=TRUE); gs$RBC_other<-c("Car1","Ca1","Car2","Slc4a1","Spta1","Sptb","Ank1","Epb42","Prdx2","Blvrb","Bpgm","Cat"); gs$plasma<-c("Alb","Trf","Tf","Apoa1","Apoa4","Serpina1a","Serpina1b","Serpina1c","Serpina1d","Serpina1e","Serpina3k","Fga","Fgb","Fgg","Hpx","C3","Ttr","Gc","A2m","Pzp","Mug1","Ahsg","Hp","Apoh","Plg","Cp","Kng1"); gs$Ig<-grep("^Igh|^Igk|^Igl",al,value=TRUE)
gs$keratin<-grep("^Krt[0-9]+",al,value=TRUE); gs$choroid<-c("Ttr","Folr1","Kl","Clic6","Otx2","Aqp1","Enpp2","Cldn2","Slc4a5","Sostdc1","Igfbp2","Kcne2"); gs$myelin<-c("Mbp","Plp1","Mog","Mag","Cnp","Mobp","Cldn11","Opalin","Sirt2","Bcas1","Ermn","Nfasc","Plekhb1")
gs$astro<-c("Gfap","Aqp4","Slc1a3","Slc1a2","Aldh1l1","Gja1","S100b","Glul","Aldoc","Fabp7"); gs$microglia<-c("Aif1","Itgam","Cx3cr1","C1qa","C1qb","C1qc","Csf1r","Tmem119","Coro1a")
gs$thalamus<-c("Tcf7l2","Prkcd","Rora","Ptpn3","Slc17a6","Lef1","Vamp1","Pvalb","Nefh","Cplx1","Ramp3","Zfhx3"); gs$cortex_striat<-c("Satb2","Ctgf","Lamp5","Ppp1r1b","Adora2a","Drd1","Gpr88","Pde10a","Rgs9","Rasgrp2"); gs$hippo<-c("Prox1","Wfs1","Spink8","Neurod6","Zbtb20","Fibcd1","Ociad2","Calb1","Calb2","Grik4","Nectin3","Pvrl3","Bok","Crlf1","Nrgn","Hpca")
gs$synaptic_vesicle<-c("Syp","Syn1","Syn2","Sv2a","Sv2b","Syt1","Vamp2","Slc17a7","Slc32a1","Snap25","Stx1a","Stx1b","Synpr","Rab3a"); gs$PSD<-c("Dlg4","Shank1","Shank2","Shank3","Homer1","Grin1","Grin2a","Grin2b","Gria1","Gria2","Camk2a","Syngap1","Dlgap1")
co<-cp; Z<-No[cp,]; zs<-s8[cp]
sc<-t(sapply(gs,function(x){k<-zs%in%x; if(sum(k)==0)return(rep(NA,8)); m<-Z[k,,drop=FALSE]; apply(sweep(m,1,rowMeans(m)),2,median)})); colnames(sc)<-colnames(Z)
nn<-sapply(gs,function(x)sum(zs%in%x)); d<-model.matrix(~grp+b)
pI<-prcomp(t(I))$x; bc<-removeBatchEffect(I,batch=b,design=model.matrix(~grp)); pB<-prcomp(t(bc))$x
tt<-t(apply(sc,1,function(v)if(anyNA(v))rep(NA,4)else{m<-summary(lm(v~grp+b))$coef;c(m[2,1],m[2,4],m[3,1],m[3,4])})); colnames(tt)<-c("ACT-Sham","p","B2-B1","p_b")
vb<-function(v)if(anyNA(v))rep(NA,4)else{r<-residuals(lm(v~b));c(cor(v,pI[,1]),cor(v,pI[,2]),cor(r,pB[,1]),cor(r,pB[,2]))}
cc<-t(apply(sc,1,vb));colnames(cc)<-c("PC1raw","PC2raw","PC1bc","PC2bc")
cat("== composition scores, complete-case proteins\n");print(round(cbind(n=nn,sc,tt,cc),2))
save(gs,sc,nn,file="sets.RData"); write.table(round(sc,4),"sc.tsv",sep="\t",quote=FALSE)
cat("== single markers (normalised log2)\n"); mk<-c("Hba","Hba-a1","Hbb-b1","Hbb-b2","Hbb-bt","Hbb-bs","Alb","Trf","Ttr","Igkc","Krt1","Krt5","Krt10","Krt14","Krt2","Krt77","Prss1","Mbp","Plp1","Mog","Gfap","Vamp1","Pvalb","Nefh","Prkcd","Wfs1","Calb1","Prox1","Lmnb1","Lmna","Hist1h4a","Hist1h1e","Hist1h1c","H2afv","Mecp2","Car1","Ca1","Ca2","Slc4a1")
k<-s8%in%mk; o<-data.frame(sym=s8[k],round(No[k,],1),fc=round(a$logFC[k],2),p=signif(a$P.Value[k],2)); print(o[order(match(o$sym,mk)),])
cat("grep globin/Ig\n");k<-grepl("^(Hb|Ig[hkl]|Krt)",s8)|rownames(No)%in%c("Q61649","Q65ZC0","A0A097PUD0","Q9CWS5");print(data.frame(s8[k],round(No[k,],1),fc=round(a$logFC[k],2)))
cat("== correlation among key scores over 8 samples, pair-adjusted residual\n"); kk<-c("mito_inner_GO","oxphos","mito_matrix_GO","RP_cyto","chromatin_GO","histone","synapse_GO","cytosol_GO","myelin","plasma","thalamus"); rr<-apply(sc[kk,],1,function(v)residuals(lm(v~b)));print(round(cor(rr),2)); cat("within groups too (resid group+pair)\n");rr<-apply(sc[kk,],1,function(v)residuals(lm(v~grp+b)));print(round(cor(rr),2))
