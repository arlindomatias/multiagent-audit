# Molecular weight of the 'Up' calls and of the GSEA leading edges (published tables)
# Run from a scratch folder that holds a clone of the repository in ./proteomics
# Expected: every Up call <= 36.8 kDa; every NES>0 term has a leading-edge median MW < 30 kDa
import pandas as pd
from math import comb
a=pd.read_csv('proteomics/results/ACT_vs_Sham_limma_all.csv');p=pd.read_csv('proteomics/data/processed.csv')
m=p.set_index('Protein')['Mol. weight [kDa]'].replace(0,float('nan')); a['mw']=a.Protein.map(m)
u=a[a.status=='Up'].mw; print('Up calls MW max',u.max(),'n',len(u),'; share of tested proteins at or below',(a.mw<=u.max()).mean())
b=a.drop_duplicates('SYMBOL').set_index('SYMBOL').mw
for n in('gsea_GO','gsea_KEGG'):
    g=pd.read_csv(f'proteomics/results/{n}.csv'); g['le']=[b.reindex(x.split('/')).dropna().median() for x in g.core_enrichment]
    for s,v in (('NES>0',g[g.NES>0]['le']),('NES<0',g[g.NES<0]['le'])): print(n,s,len(v),'leading-edge median MW: min',v.min(),'median',v.median(),'max',v.max())
