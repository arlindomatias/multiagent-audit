#!/usr/bin/env python3
"""Prove that a restructuring changed no data. Every file is covered, versioned or not (except .git, .snakemake and caches of Python).

snapshot.py save <repository> <snapshot.json>                     before: SHA-256 and time of every file
snapshot.py compare <snapshot.json> <repository> [--moves moves.tsv]   after: exit code 1 if data changed or a file is missing"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

from moves import move, read_moves, walk

EDITABLE = {".md", ".py", ".r", ".sh", ".yaml", ".yml", ".html", ".toml", ".cfg", ".gitignore", "Snakefile", ".gitkeep", ".log"}


def sha(p):
    with open(p, "rb") as fh:
        return hashlib.file_digest(fh, "sha256").hexdigest()


def outputs(p):
    """Hash of a notebook without the source of its cells: saved outputs, metadata and cell order."""
    nb = json.loads(p.read_text())
    for c in nb.get("cells", []):
        c.pop("source", None)
    return hashlib.sha256(json.dumps(nb, sort_keys=True).encode()).hexdigest()


ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
sp = ap.add_subparsers(dest="cmd", required=True)
s = sp.add_parser("save"); s.add_argument("repo"); s.add_argument("out")
c = sp.add_parser("compare"); c.add_argument("snapshot"); c.add_argument("repo"); c.add_argument("--moves")
a = ap.parse_args()
root = Path(a.repo).resolve()
if a.cmd == "save":
    files = {f: [sha(root / f), (root / f).stat().st_mtime_ns] for f in walk(root)}
    # environment files are kept whole: smk_relocate.py tells edited comments from edited packages
    envs = {f: (root / f).read_text() for f in files if f.endswith((".yaml", ".yml")) and "dependencies:" in (root / f).read_text(errors="replace")}
    Path(a.out).write_text(json.dumps({"root": str(root), "files": files, "envs": envs,
                                       "notebooks": {f: outputs(root / f) for f in files if f.endswith(".ipynb")}}))
    print(f"{len(files)} files recorded in {a.out}")
    sys.exit()
snap = json.loads(Path(a.snapshot).read_text())
old, notebooks = snap["files"], snap.get("notebooks", {})
mv = read_moves(a.moves)
same, edited, data, missing, removed = 0, [], [], [], []
for f, (h, _) in old.items():
    n = move(f, mv)
    if n is None:
        removed.append(f)
    elif not (root / n).is_file():
        missing.append(f"{f} -> {n}")
    elif sha(root / n) == h:
        same += 1
    else:
        ok = outputs(root / n) == notebooks[f] if f in notebooks else {Path(f).suffix.lower(), Path(f).name} & EDITABLE
        (edited if ok else data).append(f"{f} -> {n}" if n != f else f)
print(f"identical {same} | edited code, text or reports {len(edited)} | removed on purpose {len(removed)} | DATA CHANGED {len(data)} | MISSING {len(missing)}")
for title, x in (("data changed", data), ("missing", missing), ("removed on purpose", removed), ("edited (review the diff)", edited)):
    if x:
        print(f"\n{title}:", *x, sep="\n  ")
sys.exit(bool(data or missing))
