# Run from the repository root: python3 <this file>. Expected output: check_tables_report.out.txt
import base64, hashlib, re
import numpy as np, pandas as pd
t=pd.read_csv("results/ACT_vs_Sham_limma_all.csv"); d=t[t.status!="NS"]
print("status",t.status.value_counts().to_dict(),"DE file rows",len(pd.read_csv("results/ACT_vs_Sham_limma_DE.csv")),"robust",t.robust_noimp.sum())
print("P<0.01:",(t["P.Value"]<.01).sum(),"expected",len(t)*.01,"| P<0.05:",(t["P.Value"]<.05).sum(),"expected",len(t)*.05,"| min FDR",t["adj.P.Val"].min())
print("first five 0.02 bins",np.histogram(t["P.Value"],50,(0,1))[0][:5],"flat =",len(t)/50)
m=(t.n_missing_Sham+t.n_missing_ACT); t["miss"]=m; d=t[t.status!="NS"]
ok=t.noimp_logFC.notna()
r=lambda q:round(q.logFC.corr(q.noimp_logFC),3)
print("no estimate without imputation:",(~ok).sum(),"| r all",r(t[ok]),"| complete n",(m==0).sum(),"r",r(t[ok&(m==0)]),"max diff",(t[m==0].logFC-t[m==0].noimp_logFC).abs().max(),"| >=1 missing n",(ok&(m>0)).sum(),"r",r(t[ok&(m>0)]))
x=t[ok&(m>0)]; print("opposite sign among >=1 missing:",round((np.sign(x.logFC)!=np.sign(x.noimp_logFC)).mean(),3))
print("calls by missing>0 and robust:\n",pd.crosstab(d.miss>0,d.robust_noimp))
print("robust with missing:",d[(d.miss>0)&d.robust_noimp][["SYMBOL","miss"]].values.tolist())
print("calls without symbol:",d[d.SYMBOL.isna()|(d.SYMBOL=="")][["Protein","protein_name","logFC","P.Value","robust_noimp"]].values.tolist())
for n in ("GO","KEGG"):
    g=pd.read_csv(f"results/gsea_{n}.csv"); g["Count"]=g.core_enrichment.str.split("/").str.len(); g["GeneRatio"]=g.Count/g.setSize
    print(n,len(g),"NES>0",(g.NES>0).sum(),"NES<0",(g.NES<0).sum())
    for s in (1,-1):
        q=g[np.sign(g.NES)==s].sort_values("p.adjust").head(10); print(q[["Description","NES","p.adjust","Count","setSize","GeneRatio"]].round(4).to_string())
    print("top 15 by p.adjust:",g.sort_values("p.adjust").head(15).Description.tolist()); print("top 30: NES<0:",(g.sort_values("p.adjust").head(30).NES<0).sum())
h=open("reports/report.html").read()
I=re.findall(r'<img[^>]*?src="data:image/png;base64,([^"]+)"[^>]*?alt="([^"]+)"',h) or [(b,a) for a,b in re.findall(r'<img[^>]*?alt="([^"]+)"[^>]*?src="data:image/png;base64,([^"]+)"',h)]
print("embedded images",len(I),"identical to plots/:",sum(base64.b64decode(b)==open("plots/"+a,"rb").read() for b,a in I))
x=re.sub(r"<(script|style).*?</\1>","",h,flags=re.S).lower(); print({w:x.count(w) for w in ("exploratory","limitation","enrichment map","circular","ranking")})
