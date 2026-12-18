#!/usr/bin/env python3
"""Check the links of the versioned Markdown and HTML files. Usage: check_links.py <repository> [--online]

Relative links, and links to this repository on GitHub or GitHub Pages, are checked against the files on disk.
--online also requests the other links to repositories or sites of the same owner. Nothing is changed."""
import argparse
import re
import subprocess
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import unquote

ap = argparse.ArgumentParser()
ap.add_argument("repo"); ap.add_argument("--online", action="store_true")
a = ap.parse_args()
R = Path(subprocess.check_output(["git", "-C", a.repo, "rev-parse", "--show-toplevel"], text=True).strip())
url = subprocess.run(["git", "-C", str(R), "remote", "get-url", "origin"], capture_output=True, text=True).stdout.strip()
m = re.search(r"github\.com[:/]([^/]+)/(.+?)(?:\.git)?$", url)
owner, name = m.groups() if m else ("", R.name)
own = re.compile(rf"https://(?:{re.escape(owner)}\.github\.io/{re.escape(name)}|github\.com/{re.escape(owner)}/{re.escape(name)}/(?:tree|blob)/[^/]+)/(.*)", re.I)
n = bad = 0
other = {}
for f in subprocess.check_output(["git", "-C", str(R), "ls-files", "-z", "*.md", "*.html"], text=True).split("\0"):
    if not f or not (R / f).is_file() or "multiqc" in f.lower():  # MultiQC pages hold JavaScript that looks like links
        continue
    t = (R / f).read_text(errors="replace")
    links = re.findall(r"\]\(<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\)", t) if f.endswith(".md") else \
        re.findall(r"<a\b[^>]*?\shref=\"([^\"]+)\"", re.sub(r"(?s)<script\b.*?</script>", "", t))
    for link in sorted(set(links)):
        target = unquote(link.split("#")[0].split("?")[0])
        if not target or re.match(r"(mailto|data|javascript):", target):
            continue
        if k := own.match(target):
            q = R / k[1]
        elif re.match(r"https?:", target):
            if owner and re.search(rf"(github\.com/{re.escape(owner)}\b|{re.escape(owner)}\.github\.io)", target, re.I):
                other.setdefault(target, f)
            continue
        else:
            q = (R / f).parent / target
        n += 1
        if not q.exists():
            bad += 1
            print(f"BROKEN {f} -> {link}")
print(f"links to files: {n}, broken: {bad}")


def get(u):
    try:
        return urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "link-check"}), timeout=60).status
    except urllib.error.HTTPError as e:
        return e.code
    except Exception as e:
        return type(e).__name__


if a.online:
    for u, r in zip(other, ThreadPoolExecutor(5).map(get, other)):
        if r != 200:
            bad += 1
            print(f"FAILED {r} {other[u]} -> {u}")
    print(f"online links of the same owner: {len(other)}")
elif other:
    print(f"links to other repositories or sites of the same owner, not tested (--online): {len(other)}")
sys.exit(bool(bad))
