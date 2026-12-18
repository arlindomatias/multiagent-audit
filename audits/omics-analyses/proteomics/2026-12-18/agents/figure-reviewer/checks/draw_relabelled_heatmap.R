# After check_model_figures.R with a demo folder: Rscript <this file> <demo folder> <output.png>
# Draws the repository heatmap for a WRONG labelling (Sham_1, Sham_4, ACT_2, ACT_3 called "ACT"): 44 "calls".
# Expected: the two false groups separate as cleanly as in plots/heatmap_DE.png.
library(pheatmap); a <- commandArgs(TRUE); pick <- NULL
for(f in list.files(a[1],"^perm_.*rds$",full.names=TRUE)){z <- readRDS(f)
 k <- sort(colnames(z$x)[z$h=="ACT"]); if(identical(k,sort(c("Sham_1","Sham_4","ACT_2","ACT_3")))||identical(k,sort(c("Sham_2","Sham_3","ACT_1","ACT_4")))) pick <- z}
o <- order(pick$h!="Sham"); x <- pick$x[,o]; an <- data.frame(false_group=pick$h[o],row.names=colnames(x)); cat(nrow(x),"rows\n")
png(a[2],900,1000,res=130); pheatmap(x,scale="row",cluster_cols=FALSE,show_rownames=FALSE,annotation_col=an,main="Relabelled samples (false groups), P < 0.01"); invisible(dev.off())
