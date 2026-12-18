"""Compares GO/KEGG tables and the limma table between commits (analysis code of the enrichment unchanged).
Run from the repository root:  python3 audit/2026-12-18/agents/reproducibility-checker/checks/enrichment_history.py
Expected: KEGG 13, 13, 12; GO 113, 113, 104; DE 38 in all; max logFC diff 0.0; GO shared 92."""
import subprocess,io,pandas as pd
G=lambda c,f:pd.read_csv(io.StringIO(subprocess.run(['git','show',f'{c}:{f}'],capture_output=True,text=True,check=True).stdout))
K={c:G(c,'results/gsea_KEGG.csv') for c in('24eb0dc','277a619','3184f34')}
for c,d in K.items():
    go=G(c,'results/gsea_GO.csv');de=G(c,'results/ACT_vs_Sham_limma_DE.csv')
    print(c,'KEGG',len(d),'GO',len(go),'DE',len(de),'m~',round(d['p.adjust'][0]/d.pvalue[0]),dict(zip(d.ID.str[3:],d.setSize)))
a=G('277a619','results/ACT_vs_Sham_limma_all.csv').set_index('Protein').logFC;b=G('3184f34','results/ACT_vs_Sham_limma_all.csv').set_index('Protein').logFC
print('max logFC diff',(a-b.reindex(a.index)).abs().max())
x,y=G('277a619','results/gsea_GO.csv'),G('3184f34','results/gsea_GO.csv');print('GO shared',len(set(x.ID)&set(y.ID)),len(x),len(y))
print(subprocess.run(['git','show','277a619:results/session_info.txt'],capture_output=True,text=True).stdout[:200])
