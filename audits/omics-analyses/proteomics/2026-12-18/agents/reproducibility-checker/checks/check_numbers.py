"""Recomputes the numbers in README.md, CLAUDE.md and the report text from the tables; prints a Markdown table.
Run from the repository root:  python3 audit/2026-12-18/agents/reproducibility-checker/checks/check_numbers.py
Expected at a5f4aa4: 'checked 60 mismatched 0' on the last line (the count may grow with new rows).
"""
import pandas as pd, numpy as np, re
from pathlib import Path
tt = pd.read_csv("results/ACT_vs_Sham_limma_all.csv"); de = pd.read_csv("results/ACT_vs_Sham_limma_DE.csv")
go = pd.read_csv("results/gsea_GO.csv"); ke = pd.read_csv("results/gsea_KEGG.csv")
summ = pd.read_csv("results/run_summary.csv").set_index("key")["value"]
raw = pd.read_csv("data/processed.csv"); s = [c for c in raw if re.match(r"(Sham|ACT)_\d$", c)]
x = raw[s] > 0; sh, ac = s[:4], s[4:]
kept = int((np.maximum(x[sh].sum(axis=1), x[ac].sum(axis=1)) >= 3).sum())
# calls recomputed from P and logFC, not from the status column
up = tt[(tt["P.Value"] < .01) & (tt.logFC > .5)]; dn = tt[(tt["P.Value"] < .01) & (tt.logFC < -.5)]; d = pd.concat([up, dn])
rob = d[(d["noimp_P.Value"] < .01) & (d.noimp_logFC.abs() > .5) & (np.sign(d.noimp_logFC) == np.sign(d.logFC))]
gs, ks = go[go["p.adjust"] < .05], ke[ke["p.adjust"] < .05]
cor = round(tt[["logFC", "noimp_logFC"]].dropna().corr().iloc[0, 1], 3)
fdr = int((tt["adj.P.Val"] < .05).sum())
R, K, C = "report", "README.md", "CLAUDE.md"
rows = [(R, "KPI samples", 8, len(s)), (R, "KPI proteins tested", 5200, kept), (R, "KPI up in ACT", 29, len(up)), (R, "KPI down in ACT", 9, len(dn)),
 (R, "KPI robust calls", 20, len(rob)), (R, "KPI DE calls", 38, len(d)), (R, "KPI GSEA GO", 104, len(gs)), (R, "KPI GSEA KEGG", 12, len(ks)),
 (R, "Study design: Sham samples", 4, len(sh)), (R, "Study design: ACT samples", 4, len(ac)),
 (R, "Input: protein groups", 5514, len(raw)), (R, "Input: pass filter", 5200, len(tt)),
 (R, "DE: FDR < 0.05 proteins", 0, fdr), (R, "DE: expected by chance below P < 0.01", 52, round(len(tt) * .01)),
 (R, "DE: text total / up / down", "38/29/9", f"{len(d)}/{len(up)}/{len(dn)}"),
 (R, "Sensitivity: r", 0.655, cor), (R, "Sensitivity: calls that do not hold", 18, len(d) - len(rob)),
 (R, "Sensitivity: no estimate without imputation", 4, int(d.noimp_logFC.isna().sum())),
 (R, "GO enriched in ACT", 79, int((gs.NES > 0).sum())), (R, "GO enriched in Sham", 25, int((gs.NES < 0).sum())),
 (R, "KEGG enriched in ACT", 12, int((ks.NES > 0).sum())), (R, "KEGG enriched in Sham", 0, int((ks.NES < 0).sum())),
 (R, "ORA: set sizes up / down", "29/9", f"{len(up)}/{len(dn)}"), (R, "ORA: significant terms", 0, int(summ["n_ora"])),
 (K, "protein groups", 5514, len(raw)), (K, "tested", 5200, len(tt)), (K, "pass FDR", 0, fdr), (K, "up", 29, len(up)), (K, "down", 9, len(dn)),
 (K, "robust of 38", "20/38", f"{len(rob)}/{len(d)}"), (K, "GO terms", 104, len(gs)), (K, "KEGG pathways", 12, len(ks)), (K, "n per group", "4/4", f"{len(sh)}/{len(ac)}"),
 (K, "in ACT: mitochondrial inner membrane, oxidative phosphorylation", "NES > 0", "NES > 0" if (gs[gs.Description.isin(["mitochondrial inner membrane", "oxidative phosphorylation"])].NES > 0).sum() == 2 else "no"),
 (K, "in ACT: ribosome, translation at synapse", "NES > 0", "NES > 0" if (gs[gs.Description.isin(["ribosome", "translation at synapse"])].NES > 0).sum() == 2 else "no"),
 (K, "in ACT: G protein activity", "NES > 0", "NES > 0" if (gs[gs.Description == "G protein activity"].NES > 0).all() else "no"),
 (K, "in ACT: neurodegeneration (KEGG mmu05022)", "NES > 0", "NES > 0" if (ks[ks.ID == "mmu05022"].NES > 0).all() else "no"),
 (K, "lower in ACT: chromatin organization / binding", "NES < 0", "NES < 0" if (gs[gs.Description.isin(["chromatin organization", "chromatin binding"])].NES < 0).sum() == 2 else "no"),
 (C, "proteins in processed.csv", 5514, len(raw)), (C, "columns of processed.csv", 14, raw.shape[1])]
miss = dict(kv.split("=") for kv in summ["missing_per_sample"].split("; "))
rows += [(R, f"Table 1 / run_summary missing {c}", int(miss[c]), int((~x[c]).sum())) for c in s]
rows += [("run_summary.csv", k, v, w) for k, v, w in [("n_up", int(summ.n_up), len(up)), ("n_down", int(summ.n_down), len(dn)), ("n_robust_noimp", int(summ.n_robust_noimp), len(rob)),
  ("proteins_input", int(summ.proteins_input), len(raw)), ("proteins_filtered", int(summ.proteins_filtered), kept), ("cor_logfc_imp_noimp", float(summ.cor_logfc_imp_noimp), cor),
  ("n_gsea_go", int(summ.n_gsea_go), len(gs)), ("n_gsea_kegg", int(summ.n_gsea_kegg), len(ks))]]
rows += [("ACT_vs_Sham_limma_DE.csv", "rows and proteins equal to the calls", True, set(de.Protein) == set(d.Protein) and len(de) == len(d)),
         ("ACT_vs_Sham_limma_all.csv", "status column equal to P and logFC rule", True, set(tt[tt.status != "NS"].Protein) == set(d.Protein)),
         ("ACT_vs_Sham_limma_all.csv", "robust_noimp equal to rule", True, set(tt[tt.robust_noimp].Protein) == set(rob.Protein)),
         ("ACT_vs_Sham_limma_all.csv", "adj.P.Val equal to BH of P.Value", True, bool(np.allclose(np.minimum.accumulate((tt.sort_values("P.Value")["P.Value"].values * len(tt) / np.arange(1, len(tt) + 1))[::-1])[::-1].clip(max=1), tt.sort_values("P.Value")["adj.P.Val"].values)))]
print("| Source | Statement | Published | Recomputed | Match |\n|---|---|---|---|---|")
bad = 0
for a, b, p, r in rows:
    ok = p == r; bad += not ok
    print(f"| {a} | {b} | {p} | {r} | {'yes' if ok else 'NO'} |")
print(f"\nchecked {len(rows)} mismatched {bad}")
