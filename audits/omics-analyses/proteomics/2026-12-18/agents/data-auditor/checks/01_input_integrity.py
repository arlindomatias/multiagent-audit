# processed.csv vs Table S1, identifiers
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: ids equal True, all maxreldiff 0, 280 groups with >1 GN
import pandas as pd,numpy as np,re
t=pd.read_csv('Table_S1.csv'); p=pd.read_csv('proteomics/data/processed.csv')
print(t.shape,p.shape, list(t.columns))
m={f'iBAQ {g}0{i}':f'{n}_{i+1}' for g,n in ((1,'Sham'),(2,'ACT')) for i in range(4)}
print('ids equal',(t.Protein==p.Protein).all(),'dup',p.Protein.duplicated().sum())
for a,b in m.items():
    x,y=t[a].astype(float),p[b].astype(float); print(a,b,'maxreldiff',((x-y).abs()/x.clip(lower=1)).max(),'nz',(y==0).sum(),'nan',y.isna().sum(),'min>0',y[y>0].min(),'max',y.max())
for c in ('Gene names','Protein names','Fasta headers'): print(c,(t[c].fillna('')==p[c].fillna('')).sum())
print(p['Sequence length'].map(type).value_counts(), p[p['Sequence length'].isna()][['Protein','Gene names','Protein names']])
print(p[pd.to_numeric(p['Sequence length'],errors='coerce').isna()&p['Sequence length'].notna()].T)
# cross tables S1/S2/S3
for s in('Table_S2.csv','Table_S3.csv'):
    q=pd.read_csv(s)
    for _,r in q.iterrows():
        a=t[t.Protein==r.Accession]
        if len(a): print(s,r.Accession,all(abs(a.iloc[0][c]-r[c])<=1 for c in t.columns if c.startswith('iBAQ')))
        else: print(s,r.Accession,'absent')
# all zero rows
v=p[list(m.values())]; print('all zero',(v==0).all(axis=1).sum())
g=p['Gene names'].fillna('')
print('empty gene',(g=='').sum(),'multi',g.str.contains(';').sum(),'dates',g[g.str.match(r'^\d+-[A-Z][a-z]{2}|^\d{4}-|^\d+$')].tolist(), p[g.str.contains(r'(?i)sept|^mar[cdh]+\d|^dec1')][['Protein','Gene names']].values.tolist())
sep=g[g.str.contains(r'[ ,/|]')];print('othersep',len(sep),sep.head(20).tolist())
f=g.str.split(';').str[0];d=f[(f!='')&f.duplicated(keep=False)];print('dup first symbol rows',len(d),'symbols',d.nunique(),d.value_counts().head(10).to_dict())
h=p['Fasta headers'].fillna('')
print('con/rev',p.Protein.str.contains('CON_|REV_').sum(),h.str.contains('CON_|REV_').sum(),'species non mouse',(~h.str.contains('musculus')).sum())
print(p[(~h.str.contains('musculus'))][['Protein','Protein names','Fasta headers']].head(12).values.tolist())
gn=h.apply(lambda s:sorted(set(re.findall(r'GN=(\S+)',s)))); 
print('groups with >1 distinct GN in header',(gn.map(len)>1).sum())
print(p[g==''][['Protein','Protein names','Fasta headers']].assign(h=lambda d:d['Fasta headers'].astype(str).str[:130]).drop(columns='Fasta headers').to_string())
