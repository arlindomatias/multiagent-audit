"""Workbook vs processed.csv, flags, duplicates. Run: python3 check_prepare.py <repo>  (needs openpyxl, pandas).
Expected: 8 iBAQ columns equal to the workbook; counts of contaminant/reverse ids printed."""
import sys, re, openpyxl, pandas as pd
R = sys.argv[1]
wb = openpyxl.load_workbook(R+"/data/ijms-730741-SI.xlsx", read_only=True, data_only=True)
print(wb.sheetnames)
rows = list(wb["Table S1"].iter_rows(values_only=True))
for r in rows[:3]: print([(i,v) for i,v in enumerate(r) if v is not None])
body = [r for r in rows[3:] if r[0] not in (None,"")]
print("rows with id", len(body), "rows without id but other annotation/iBAQ", sum(1 for r in rows[3:] if r[0] in (None,"") and any(v is not None for v in r[1:14])))
p = pd.read_csv(R+"/data/processed.csv", dtype={"Protein":str})
print("processed", p.shape, "ids equal", list(p.Protein)==[str(r[0]) for r in body])
for k,c in enumerate(p.columns[6:], 6):
    w = pd.Series([float(r[k] or 0) for r in body]); print(c, "<-", rows[2][k], "max abs diff", (w-p[c]).abs().max())
print("negative/NA iBAQ", (p.iloc[:,6:]<0).sum().sum(), p.iloc[:,6:].isna().sum().sum())
for pat in ("CON_","REV_","KRT|Krt","ALBU|Alb$","TRYP_PIG"): 
    h = p[p.Protein.str.contains(pat)|p["Fasta headers"].fillna("").str.contains(pat)|p["Gene names"].fillna("").str.contains("^(?:"+pat+")")]
    print(pat, len(h), h["Gene names"].fillna("").head(20).tolist())
hd = p["Fasta headers"].fillna("")
print("headers without OS=Mus musculus:", (~hd.str.contains("Mus musculus")).sum()); print(p[~hd.str.contains("Mus musculus")].iloc[:15,:4].to_string())
g = p["Gene names"].fillna("")
print("blank gene", (g=="").sum(), "multi-symbol", g.str.contains(";").sum(), "multi-protein id", p.Protein.str.contains(";").sum(), "dup protein id", p.Protein.duplicated().sum())
f = g.str.split(";").str[0]; print("dup first symbol: rows", f[f!=""].duplicated(keep=False).sum(), "symbols", f[(f!="")&f.duplicated()].nunique())
print("date-like", g[g.str.contains(r"^\d|-(?:Mar|Sep|Dec)$|^(?:Mar|Sep|Dec)-?\d")].tolist()[:20])
print("all-zero rows", (p.iloc[:,6:].sum(axis=1)==0).sum())
