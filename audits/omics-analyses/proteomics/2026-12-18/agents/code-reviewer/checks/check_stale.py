"""Stale optional outputs: does report.py embed KEGG/ORA files that the current run did not make?
Run on a COPY of the repo (it modifies files): python3 check_stale.py <copy>   (needs pandas, markdown)
Simulates run_summary of a run with KEGG unavailable (n_gsea_kegg = NA) and an ORA table left by an older run.
Expected: the report still shows "12 KEGG pathways" and the fake ORA term, i.e. stale files enter silently."""
import sys, os, types, re, runpy, html, yaml
os.chdir(sys.argv[1]); S = os.path.abspath("scripts"); cfg = yaml.safe_load(open("config/config.yaml"))
s = open("results/run_summary.csv").read(); open("results/run_summary.csv","w").write(s.replace('"n_gsea_kegg","12"','"n_gsea_kegg",NA'))
open("results/ora_GO_BP_up_down.csv","w").write('"Cluster","ID","Description","GeneRatio","p.adjust","geneID"\n"up","GO:0","STALE ORA TERM","1/2",0.01,"X"\n')
N = types.SimpleNamespace
sm = N(scriptdir=S, config=cfg, output=N(html="reports/stale_test.html"),
  input=N(top_table="results/ACT_vs_Sham_limma_all.csv", go="results/gsea_GO.csv", summary="results/run_summary.csv", session="reports/sessionInfo.txt",
          config=["config/config.yaml"], envs=["env/limma.yaml"], code=["scripts/ACT_mcelroy_limma_ijms730741.R"]),
  params=N(title="t", subtitle="s", design="d", notes="n", pipeline="p", input_text="i"))
runpy.run_path("scripts/report.py", init_globals={"snakemake": sm})
t = html.unescape(re.sub("<[^>]+>","",open("reports/stale_test.html").read()))
print("KEGG stale shown:", "12 KEGG pathways have" in t, "| 'KEGG GSEA was not run' shown:", "KEGG GSEA was not run" in t, "| stale ORA shown:", "STALE ORA TERM" in t)
