#!/usr/bin/env python3
"""Read-only diagnosis of a repository against standard.md. Usage: check_structure.py <repository> [--type TYPE]

Prints the type of each project and what differs from the standard. Exit code: 0 nothing to fix, 1 differences, 2 not applicable."""
import argparse
import json
import os
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

SKIP = {".git", ".snakemake", "__pycache__", ".ipynb_checkpoints", "node_modules", ".venv", ".claude"}
KEEP = {".gitkeep", ".gitignore", "README.md"}
TABLES = (".csv", ".tsv", ".csv.gz", ".tsv.gz")
FIGURES = (".png", ".pdf", ".svg")
OBJECTS = (".rds", ".rdata", ".h5ad", ".h5", ".pkl", ".loom", ".npz", ".joblib")
TEXT = {".py", ".r", ".sh", ".yaml", ".yml", ".md", ".ipynb", ".txt", ".html", ".tsv", ".csv", ".qmd", ".rmd", ""}
MAX_MB = 5

ap = argparse.ArgumentParser()
ap.add_argument("repo")
ap.add_argument("--type", choices=["pipeline", "notebook", "none"], help="override the detected type")
a = ap.parse_args()
R = Path(a.repo).resolve()


def git(*args):
    return subprocess.run(["git", "-C", str(R), *args], capture_output=True, text=True).stdout


tracked = {f for f in git("ls-files", "-z", ".").split("\0") if f}
files = []
for d, ds, fs in os.walk(R):
    ds[:] = sorted(x for x in ds if x not in SKIP)
    files += [Path(d, f).relative_to(R) for f in fs]
names = {str(f) for f in files}
found = Counter()


def say(level, text, items=()):
    found[level] += 1
    items = sorted(map(str, items))
    more = f" (+{len(items) - 4} more)" if len(items) > 4 else ""
    print(f"  [{level}] {text}" + (": " + ", ".join(items[:4]) + more if items else ""))


def declared():
    if a.type:
        return a.type, "given with --type"
    for p in (R / "CLAUDE.md", R / "README.md"):
        if p.is_file():
            m = re.search(r"^\W*Structure:\W*(pipeline|notebook|none)\b(.*)$", p.read_text(errors="replace"), re.M | re.I)
            if m:
                return m[1].lower(), f"recorded in {p.name}{m[2].rstrip()}"
    return None, ""


# ---------------------------------------------------------------- projects and types
projects = {}
for f in files:
    if f.name == "Snakefile":
        projects[f.parent] = "pipeline"
for f in files:
    if f.suffix == ".ipynb":
        p = f.parent.parent if f.parent.name == "notebooks" else f.parent
        if not any(q == p or q in p.parents for q in projects):
            projects[p] = "notebook"
for f in files:  # analysis folders without a Snakefile or notebooks
    if len(f.parts) >= 2 and f.parts[-2] in ("results", "plots"):
        p = Path(*f.parts[:-2])
        if not any(q == p or q in p.parents or p in q.parents for q in projects):
            projects[p] = "pipeline"
kind, why = declared()
print(f"Repository: {R.name}   projects found: {len(projects)}" + (f"   type: {kind} ({why})" if kind else ""))
if kind == "none" or not projects:
    print("  Not a data analysis: the standard does not apply." if kind == "none" else
          "  No Snakefile, notebook, results/ or plots/ found: probably not a data analysis. Confirm with the user.")
    sys.exit(2)
if kind:
    projects = {p: kind for p in projects}
single = list(projects) == [Path(".")]
if single:
    print("  One project in the repository root: the folders go in the root, without an extra level.")


def is_env(f):
    return f.suffix in (".yaml", ".yml") and re.search(r"^dependencies:", (R / f).read_text(errors="replace"), re.M)


def check_env(e):
    s = (R / e).read_text(errors="replace")
    m = re.search(r"^name:\s*(\S+)", s, re.M)
    if not m or m[1] != e.stem:
        say("FIX", f"environment name is {m[1] if m else 'missing'}, the file is {e.name}", [e])
    if str(e.with_suffix("")) + ".linux-64.pin.txt" not in names:
        say("FIX", "environment without a lock", [e])
        if free := [d for d in re.findall(r"^\s+-\s+([\w.\-]+)\s*(?:#.*)?$", s, re.M) if d not in ("conda-forge", "bioconda", "defaults", "nodefaults", "pip")]:
            say("CHECK", f"{e.name}: packages without a version", free)


top_dir = Path(git("rev-parse", "--show-toplevel").strip() or R)
several = sum(t == "pipeline" for t in projects.values()) > 1

# ---------------------------------------------------------------- each project
for p, t in sorted(projects.items()):
    print(f"\n{p if str(p) != '.' else '(root)'}   type: {t}")
    inside = [f for f in files if p in f.parents or p == Path(".")]
    inside = [f for f in inside if not any(q != p and q in f.parents and p in (q, *q.parents) for q in projects)]
    rel = {f: f.relative_to(p) for f in inside}
    top = {r.parts[0] for r in rel.values() if len(r.parts) > 1}
    smk = R / p / "Snakefile"
    uses_shared = t == "pipeline" and smk.is_file() and re.search(r"(?:\.\./)+scripts/envs/", smk.read_text(errors="replace"))
    need = ["data", "results", "plots"] + ([] if uses_shared else ["envs"]) + (["reports"] if t == "pipeline" else ["notebooks"])
    shared = smk.is_file() and re.search(r"^include\s*:", smk.read_text(errors="replace"), re.M)
    if miss := [x for x in need if not (R / p / x).is_dir()]:
        say("CHECK" if shared and miss == ["envs"] else "FIX", "missing folders" + (" (the included file may have its own envs/)" if shared else ""), miss)
    if not any(r.parts[0] == "README.md" for r in rel.values()):
        say("FIX", "no README.md")
    extra = top - set(need) - {"logs", "cache", "config", "scripts", "reports", "envs", "profiles"}
    if extra and not (p == Path(".") and len(projects) > 1):
        say("CHECK", "folders outside the standard", extra)

    def of(folder):
        return [f for f, r in rel.items() if r.parts[0] == folder and len(r.parts) > 1 and f.name not in KEEP]

    if x := [r for r in of("results") if not r.name.lower().endswith(TABLES)]:
        say("FIX", "results/ must hold tables only; other files", [f"{n} {e}" for e, n in Counter(
            "".join(f.suffixes[-2:]) if f.suffix == ".gz" else f.suffix or f.name for f in x).most_common()])
    if x := [r for r in of("plots") if not r.name.lower().endswith(FIGURES)]:
        say("FIX", "plots/ must hold figures only", x)
    if x := [f for f, r in rel.items() if f.name.lower().endswith(FIGURES) and r.parts[0] not in ("plots", "data", "cache", "reports", "docs")
             and "audit" not in r.parts and "results" != r.parts[0]]:
        say("FIX", "figures outside plots/", {str(f.parent) for f in x})
    unversioned = [f for f in of("results") + of("plots") if f.name.lower().endswith(TABLES + FIGURES) and str(f) not in tracked]
    if unversioned:
        say("FIX", f"{len(unversioned)} tables or plots are not versioned (check .gitignore)", {str(f.parent) for f in unversioned})

    envs = [f for f in rel if is_env(f) and f.parts[:2] != ("scripts", "envs")]
    for e in envs:
        if rel[e].parts[0] != "envs":
            say("FIX", "environment outside envs/", [e])
        check_env(e)

    if t == "pipeline":
        smk = R / p / "Snakefile"
        if not smk.is_file():
            say("FIX", "no Snakefile")
        else:
            s = smk.read_text(errors="replace")
            rules = re.split(r"^(?=(?:rule|checkpoint)\s+\w+\s*:)", s, flags=re.M)[1:]
            nolog = [re.match(r"\w+\s+(\w+)", b)[1] for b in rules if not re.search(r"^\s+log\s*:", b, re.M)
                     and re.search(r"^\s+(shell|script|run|notebook|wrapper)\s*:", b, re.M)]
            if nolog:
                say("FIX", "rules without log", nolog)
            if re.search(r"^include\s*:", s, re.M):
                say("CHECK", "the Snakefile includes other files")
            if several and re.search(r"^\s+conda\s*:", s, re.M):
                prof = R / p / "profiles/default/config.yaml"
                m = re.search(r"^conda-prefix:\s*[\"']?\$PWD/([^\s\"'#]+)", prof.read_text(), re.M) if prof.is_file() else None
                if not m or (R / p / m[1]).resolve() != top_dir / ".snakemake/conda":
                    say("FIX", "environments are not installed in .snakemake/conda of the repository root (profiles/default/config.yaml)")
            if "reports/report.html" not in s:
                say("FIX", "no rule writes reports/report.html")
        own = [f for f, r in rel.items() if r.parts[0] == "scripts" and f.suffix.lower() in (".r", ".py", ".sh")]
        if own and not (p == Path(".")):
            say("FIX", "scripts inside the project (they go in the repository-level scripts/<role>/)", own)
        if not any(r.parts[0] in ("config.yaml", "config") for r in rel.values()):
            say("FIX", "no config.yaml")
    else:
        if (R / p / "Snakefile").is_file():
            say("CHECK", "a notebook project with a Snakefile")
        nbs = [f for f in inside if f.suffix == ".ipynb"]
        if x := [f for f in nbs if rel[f].parts[0] != "notebooks"]:
            say("FIX", "notebooks outside notebooks/", x)
        if x := [f.name for f in nbs if not re.match(r"\d", f.name)]:
            say("CHECK", "notebooks without a number", x)
        empty, part, kernels, outside = [], [], set(), set()
        for f in nbs:
            n = json.loads((R / f).read_text())
            code = [c for c in n["cells"] if c["cell_type"] == "code" and "".join(c["source"]).strip()]
            done = sum(bool(c.get("execution_count")) for c in code)
            (empty if not done else part if done < len(code) else []).append(f.name)
            kernels.add(n["metadata"].get("kernelspec", {}).get("name"))
            if re.search(r"""["'](?:\.\./){2,}""", "".join("".join(c["source"]) for c in code)):
                outside.add(f.name)
        if empty:
            say("FIX", f"{len(empty)} of {len(nbs)} notebooks have no outputs", empty)
        if part:
            say("CHECK", "notebooks executed only in part", part)
        local = {e.stem for e in envs} | {m[1] for e in envs if (m := re.search(r"^name:\s*(\S+)", (R / e).read_text(), re.M))}
        if x := kernels - local - {None}:
            say("FIX", "not self-contained: kernel without an environment inside the project", x)
        for f in inside:
            if f.suffix.lower() in (".md", ".py", ".yaml", ".yml", ".sh") and not f.name.startswith("CLAUDE") and str(f) in tracked:
                deep = len(rel[f].parts) - 1
                if re.search(r"(?<![\w./])(?:\.\./){%d}(?![.])[\w]" % (deep + 1), (R / f).read_text(errors="replace")):
                    outside.add(str(rel[f]))
        if outside:
            say("CHECK", "files that point outside the project", outside)
        if not any(r.parts[0] in ("config.yaml", "config") for r in rel.values()):
            say("CHECK", "no config.yaml: are the parameters inside the notebooks?")

# ---------------------------------------------------------------- whole repository
print("\nWhole repository")
before = sum(found.values())
for e in files:
    if e.parts[:2] == ("scripts", "envs") and is_env(e):
        check_env(e)
same = {}
for f in files:
    q = next((p for p in f.parents if p in projects), None)
    if f.name.endswith(".linux-64.pin.txt") and projects.get(q, "pipeline") == "pipeline":  # notebook projects keep their own
        same.setdefault(frozenset(x.split("#")[0] for x in (R / f).read_text().splitlines() if x.startswith("http")), []).append(f)
for x in same.values():
    if len(x) > 1:
        say("FIX", "environments with the same lock (keep one in scripts/envs/)", x)
size = {f: (R / f).stat().st_size / 1e6 for f in tracked if (R / f).is_file()}
if x := [f"{f} ({s:.0f} MB)" for f, s in size.items() if s > MAX_MB]:
    say("CHECK", f"versioned files above {MAX_MB} MB", x)
if x := [f for f in tracked if f.lower().endswith(OBJECTS)]:
    say("FIX", "R or Python objects in git", x)
if x := [f for f in files if f.name == "CLAUDE.md" and str(f) not in tracked]:
    say("FIX", "CLAUDE.md not versioned (check .gitignore)", x)
personal, data = [], []
for f in size:
    if Path(f).suffix.lower() in TEXT and size[f] < 60:
        s = (R / f).read_text(errors="ignore")
        if re.search(r"(?<![\w.])/(?:home|Users)/[a-z][\w.-]*/", s):
            personal.append(f)
        elif re.search(r"""["'\s=>]/(?:mnt|media)/\w""", s):
            data.append(f)
if personal:
    say("FIX", "personal paths in versioned files", personal)
if data:
    say("FIX", "hard-coded storage paths (use $DATA)", data)
if len([f for f in tracked if Path(f).name == "html_report.py"]) > 1:
    say("FIX", "more than one html_report.py", [f for f in tracked if Path(f).name == "html_report.py"])
if "README.md" not in tracked:
    say("FIX", "no README.md in the root")
if "pipeline" in projects.values() and ".nojekyll" not in tracked and git("rev-parse", "--show-prefix").strip() == "":
    say("CHECK", "no .nojekyll (needed if the reports are published with GitHub Pages)")
if sum(found.values()) == before:
    print("  nothing to report")
print(f"\nTotal: {found['FIX']} to fix, {found['CHECK']} to check")
sys.exit(1 if found["FIX"] else 0)
