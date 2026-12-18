# Dump tables S1-S3 (raw iBAQ + annotation only) to CSV
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: Table_S1.csv with 5514 rows
import openpyxl,csv
wb=openpyxl.load_workbook('proteomics/data/ijms-730741-SI.xlsx',read_only=True)
wv=openpyxl.load_workbook('proteomics/data/ijms-730741-SI.xlsx',read_only=True,data_only=True)
for s,hr,n in (('Table S1',2,18),('Table S2',3,38),('Table S3',3,38)):
    w=csv.writer(open(s.replace(' ','_')+'.csv','w'))
    for i,r in enumerate(wv[s].iter_rows(values_only=True)):
        if i>=hr and r[0] is not None: w.writerow(r[:n])
    
types={}
for i,r in enumerate(wb['Table S1'].iter_rows(values_only=True)):
    if i>2 and r[0]:
        for j in (0,2,4,5,*range(6,18)): types.setdefault(j,{}).setdefault(type(r[j]).__name__,0); types[j][type(r[j]).__name__]+=1
print(types)
