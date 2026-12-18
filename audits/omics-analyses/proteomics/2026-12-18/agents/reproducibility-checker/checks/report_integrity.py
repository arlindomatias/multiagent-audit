"""Does reports/report.html match the committed figures, code, config, session info and tables?
Run from the repository root:  python3 audit/2026-12-18/agents/reproducibility-checker/checks/report_integrity.py
Needs pandas and markdown (here: the Anaconda base Python).
Expected at a5f4aa4: 15 figures, all identical to plots/*.png; 0 code, config or session differences;
15 code blocks; TOTAL cells 696 mismatch 0. Optional argument: file to save the report text in.
"""
import base64, hashlib, html, re, sys
from pathlib import Path
import pandas as pd
sys.path.insert(0, "scripts")
sys.dont_write_bytecode = True
from html_report import load_code_blocks, _fmt

h = Path("reports/report.html").read_text(encoding="utf-8")
imgs = re.findall(r'<img src="data:image/png;base64,([^"]+)" alt="([^"]+)"', h)
bad = [a for b, a in imgs if base64.b64decode(b) != Path("plots", a).read_bytes()]
print("figures embedded", len(imgs), "different from plots/", bad)
print("png in plots/ not in report", sorted({p.name for p in Path("plots").glob("*.png")} - {a for _, a in imgs}))
blocks = load_code_blocks(["scripts/ACT_mcelroy_limma_ijms730741.R"])
strip = lambda s: html.unescape(re.sub(r"<[^>]+>", "", s))
shown = re.findall(r'<details class="code"><summary></summary><pre><code class="r">(.*?)</code></pre>.*?</details><figure><img src="[^"]+" alt="([^"]+)"', h, re.S)
print("code blocks shown", len(shown), "different", [n for c, n in shown if strip(c) != blocks[n[:-4]][0]])
pre = [strip(x) for x in re.findall(r'<pre><code class="(?:yaml)?">(.*?)</code></pre>', h, re.S)]
print("config identical", Path("config/config.yaml").read_text().strip() in pre,
      "| sessionInfo identical", Path("reports/sessionInfo.txt").read_text().strip() in pre)

# tables
def parse(t):
    cap = strip(re.search(r"<caption>(.*?)</caption>", t, re.S).group(1)) if "<caption>" in t else ""
    rows = [[strip(c) for c in re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", r, re.S)] for r in re.findall(r"<tr>(.*?)</tr>", t, re.S)]
    return cap, rows
tabs = [parse(t) for t in re.findall(r"<table>.*?</table>", h, re.S)]
tt = pd.read_csv("results/ACT_vs_Sham_limma_all.csv"); go = pd.read_csv("results/gsea_GO.csv"); ke = pd.read_csv("results/gsea_KEGG.csv")
def expect(df): return [[_fmt(r[c], 3) for c in df.columns] for _, r in df.iterrows()]
cols = ["SYMBOL","protein_name","logFC","AveExpr","P.Value","adj.P.Val","n_missing_Sham","n_missing_ACT","robust_noimp"]
f = lambda d: d.sort_values("P.Value")[cols].assign(protein_name=lambda x: x.protein_name.astype(str).str.slice(0,50), robust_noimp=lambda x: x.robust_noimp.map({True:"yes",False:"no"}))
deg = tt[tt.status != "NS"]; dep = deg[~deg.robust_noimp]
top = lambda d, c: pd.concat([d[d.NES>0].sort_values("p.adjust").head(10), d[d.NES<0].sort_values("p.adjust").head(10)])[c]
raw = pd.read_csv("data/processed.csv"); s = [c for c in raw if c.startswith(("Sham_","ACT_"))]
samp = pd.DataFrame([[c, c.split("_")[0], "B1" if int(c[-1])<=2 else "B2", int((raw[c]>0).sum()), int((raw[c]==0).sum())] for c in s])
exp = {"Proteins quantified": samp, "Proteins up": f(tt[tt.status=="Up"]), "Proteins down": f(tt[tt.status=="Down"]),
       "DE calls that do not": dep.sort_values("P.Value")[["SYMBOL","status","logFC","P.Value","noimp_logFC","noimp_P.Value","n_missing_Sham","n_missing_ACT"]],
       "Top 10 GO": top(go, ["ONTOLOGY","ID","Description","setSize","NES","p.adjust"]), "Top 10 KEGG": top(ke, ["ID","Description","setSize","NES","p.adjust"])}
N = M = 0
for cap, rows in tabs:
    k = [k for k in exp if k in cap]
    print("TABLE", cap[:80], "| rows", len(rows)-1, end=" | ")
    if not k: print("no numeric source"); continue
    e = expect(exp[k[0]]); g = rows[1:]
    n = sum(map(len, e)); m = [(a, b) for x, y in zip(e, g) for a, b in zip(x, y) if a != b]
    assert len(e) == len(g), (len(e), len(g))
    N += n; M += len(m); print("cells", n, "mismatch", len(m), m[:3])
print("TOTAL cells", N, "mismatch", M)
Path(sys.argv[1]).write_text(re.sub(r"\n{2,}", "\n", strip(re.sub(r"<(style|script|pre|table).*?</\1>", "", h, flags=re.S)))) if len(sys.argv) > 1 else None
