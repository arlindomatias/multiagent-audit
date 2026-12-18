"""Does the report show old KEGG results when the current run had none?
Simulates, in a temporary copy, an analysis run with KEGG off/unreachable: the R script then writes
n_gsea_kegg = NA and does not touch results/gsea_KEGG.csv. Then builds the report from that state.
Run from the repository root:  python3 audit/2026-12-18/agents/reproducibility-checker/checks/stale_kegg_report.py
Expected at a5f4aa4: 'run_summary n_gsea_kegg = NA' but the report still states 12 KEGG pathways.
Needs pandas and markdown. Writes nothing in the repository.
"""
import re, runpy, shutil, sys, tempfile, os, builtins
from pathlib import Path
from types import SimpleNamespace as NS
import yaml
sys.dont_write_bytecode = True
src = Path.cwd()
with tempfile.TemporaryDirectory() as t:
    for d in ("results", "plots", "reports", "config", "env", "scripts"):
        shutil.copytree(src / d, Path(t, d))
    os.chdir(t)
    p = Path("results/run_summary.csv")
    p.write_text(p.read_text().replace('"n_gsea_kegg","12"', '"n_gsea_kegg",NA'))
    c = Path("config/config.yaml"); c.write_text(c.read_text().replace("run_kegg: true", "run_kegg: false"))
    builtins.snakemake = NS(
        scriptdir=str(Path(t, "scripts")), config=yaml.safe_load(c.read_text()),
        input=NS(top_table="results/ACT_vs_Sham_limma_all.csv", go="results/gsea_GO.csv", summary="results/run_summary.csv",
                 session="reports/sessionInfo.txt", config=["config/config.yaml"], envs=["env/limma.yaml"],
                 code=["scripts/ACT_mcelroy_limma_ijms730741.R"]),
        output=NS(html="out.html"), params=NS(title="t", subtitle="s", design="d", notes="", pipeline="p", input_text="i"))
    runpy.run_path("scripts/report.py")
    h = Path("out.html").read_text()
    print("run_summary n_gsea_kegg =", re.search(r'n_gsea_kegg",(\S+)', p.read_text()).group(1), "| run_kegg:", snakemake.config["enrichment"]["run_kegg"])
    print("report states:", re.search(r"<strong>(\d+ KEGG pathways)</strong>", h).group(1))
    print("says not run:", "KEGG GSEA was not run" in h, "| KEGG dotplot embedded:", "gsea_KEGG_dotplot.png" in h)
    os.chdir(src)
