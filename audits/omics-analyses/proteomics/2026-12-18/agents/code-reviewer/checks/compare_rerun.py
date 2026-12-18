"""Compare a rerun's results/*.csv with the committed ones.
Run from anywhere: python3 compare_rerun.py <committed repo> <rerun copy>
Expected (2026-12-18, limma 3.66.0): DE tables equal to < 1e-9; GSEA same IDs, NES/p differences printed."""
import sys, os, glob
import pandas as pd, numpy as np
a, b = sys.argv[1:3]
fa = {os.path.basename(f) for f in glob.glob(a+"/results/*.csv")}; fb = {os.path.basename(f) for f in glob.glob(b+"/results/*.csv")}
print("only committed:", fa-fb, "only rerun:", fb-fa)
for f in sorted(fa & fb):
    x, y = pd.read_csv(f"{a}/results/{f}"), pd.read_csv(f"{b}/results/{f}")
    same = open(f"{a}/results/{f}",'rb').read() == open(f"{b}/results/{f}",'rb').read()
    print(f"== {f} shape {x.shape} {y.shape} byte-identical={same}")
    key = next(k for k in ("Protein","ID","key") if k in x)
    print("  same key set:", set(x[key])==set(y[key]), " same order:", list(x[key])==list(y[key]))
    m = x.merge(y, on=key, suffixes=("_a","_b"))
    for c in x.columns:
        if c == key: continue
        u, v = m[c+"_a"], m[c+"_b"]
        if pd.api.types.is_numeric_dtype(u) and u.dtype != bool:
            d = (u-v).abs()
            print(f"  {c}: max abs diff {d.max():.3g}; max rel {(d/u.abs().replace(0,np.nan)).max():.3g}; NA mismatch {(u.isna()!=v.isna()).sum()}")
        else: print(f"  {c}: {(u.fillna('')!=v.fillna('')).sum()} differ")
