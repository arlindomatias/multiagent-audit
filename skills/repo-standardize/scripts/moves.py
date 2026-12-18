"""Shared helpers: list of files and the table of moves (tab-separated: old path or folder, new path or folder; # = comment)."""
import os
from pathlib import Path

SKIP = {".git", ".snakemake", "__pycache__", ".ipynb_checkpoints", "node_modules", ".venv"}


def walk(root):
    for d, ds, fs in os.walk(root):
        ds[:] = sorted(x for x in ds if x not in SKIP)
        for f in sorted(fs):
            p = Path(d, f)
            if p.is_file() and not p.is_symlink():
                yield p.relative_to(root).as_posix()


def read_moves(path):
    rows = []
    for line in Path(path).read_text().splitlines() if path else []:
        if line.strip() and not line.startswith("#"):
            old, new = (line.split("\t") + [""])[:2]
            rows.append((os.path.normpath(old.strip()), new.strip() and os.path.normpath(new.strip())))
    return sorted(rows, key=lambda r: -len(r[0]))  # the most specific move wins


def move(path, moves):
    """New path of a file or folder; None when it was removed on purpose (empty second column)."""
    for old, new in moves:
        if old == "." or path == old or path.startswith(old + "/"):
            if not new:
                return None
            tail = path if old == "." else path[len(old) + 1:]
            return os.path.normpath(os.path.join(new, tail))
    return path
