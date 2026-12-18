# Edge cases of the DE/ORA plotting code with 0 or 1 called proteins. Run: Rscript check_edge.R (no input files)
# Expected: both heatmap cases stop with an error (R:272-279 of the analysis script).
suppressPackageStartupMessages(library(pheatmap)); m <- matrix(rnorm(80),10,dimnames=list(paste0("p",1:10),paste0("s",1:8)))
for (ids in list(character(0),"p1")) { r <- tryCatch({hm <- m[ids,]; rownames(hm) <- make.unique(ids); pheatmap(hm,scale="row",cluster_cols=FALSE,silent=TRUE); "works"},error=function(e) paste("ERROR:",conditionMessage(e))); cat(length(ids),"called ->",r,"\n") }
