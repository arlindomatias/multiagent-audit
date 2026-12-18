# Build samples_proteomics.tsv (constants copied from 03 and 05)
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: 12 rows
import pandas as pd
L=pd.read_csv('Table_S1.csv'); q=pd.read_csv('pride/acq.tsv',sep='\t',parse_dates=['acq_utc']); q['s']=q.run.str[:3].astype(int)
sc=pd.read_csv('sc.tsv',sep='\t').T; a=pd.read_csv('proteomics/results/ACT_vs_Sham_limma_all.csv')
out=[]
import numpy as np
aw=dict(zip(['Sham_1','Sham_2','Sham_3','Sham_4','ACT_1','ACT_2','ACT_3','ACT_4'],[.77,.53,1.84,2.36,.50,.65,1.27,1.37]))
cols=[c for c in L if c.startswith('iBAQ')]; X=L[cols].replace(0,np.nan); lg=np.log2(X); R=lg.corr(); cp=lg.notna().all(axis=1)
for c in cols:
    i=int(c.split()[1]); g={1:'Sham',2:'ACT',4:'ACT-MnBuOE'}[i//100]; r=i%100+1; n=f"{g.replace('-MnBuOE','Mn')}_{r}"; d=q[q.s==i]
    rec=dict(sample=n,study_id=i,group=g,in_analysis='yes' if g in('Sham','ACT') else 'no (QC only)',replicate=r,pair='B1' if r<=2 else 'B2',
     acq_first_utc=d.acq_utc.min(),acq_last_utc=d.acq_utc.max(),n_run_headers_read=len(d),
     missing=int(X[c].isna().sum()),quantified=int(X[c].notna().sum()),median_log2_raw=lg[c].median(),median_log2_complete12=lg.loc[cp,c].median(),sd_log2=lg[c].std(),sum_iBAQ_1e9=X[c].sum()/1e9,mean_pearson_to_others=(R[c].sum()-1)/11)
    if n in aw:
        rec['imputed_in_tested']=None; rec['array_weight']=aw[n]
        for k in sc.columns: rec['score_'+k]=sc.loc[n,k]
    out.append(rec)
o=pd.DataFrame(out); imp=dict(zip(aw,[769,910,107,172,709,320,92,193])); o['imputed_in_tested']=o['sample'].map(imp)
slope=dict(zip(aw,[.68,-.54,.13,.60,-.74,-.22,.42,-.31])); o.insert(17,'MW_slope_log2_per_log10kDa',o['sample'].map(slope))
off=dict(zip(aw,[20.4,20.3,20.9,20.9,20.5,20.8,20.9,20.9])); o.insert(17,'median_complete_after_centring',o['sample'].map(off))
o=o.dropna(axis=1,how='all').round(3); o.to_csv('audit/2026-12-18/agents/data-auditor/samples_proteomics.tsv',sep='\t',index=False); print(o.iloc[:,:17].to_string())
