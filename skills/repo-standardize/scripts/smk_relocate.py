#!/usr/bin/env python3
"""Keep Snakemake from scheduling analyses only because files moved.

smk_relocate.py --snapshot before.json --new <repository> [--moves moves.tsv] [--apply]

Run it at the FINAL location, after the paths were edited and the diff was reviewed. Without --apply it only counts.
1. File times: git and copies reset them. Files get back the time they had. For edited files this is right only when every edit is a
   path, a comment or a link: that is why the review comes first.
2. Run records (.snakemake/metadata): paths of moved files are rewritten, and the environment hash is recomputed, because Snakemake
   includes the folder path in it. The old folder is the one of the project or the one of the repository root; the new one is read from
   `conda-prefix` in profiles/default/config.yaml, else it is the one of the project. The hash changes only if the stored one matches the old location and the environment file and lock are
   unchanged (except comments). A lock that was added is accepted when it equals the installed environment.
Then run `snakemake -n`: what is still scheduled needs an explanation. Do not hide it with --touch."""
import argparse
import base64
import hashlib
import json
import os
import re
from collections import Counter
from pathlib import Path

from moves import move, read_moves

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("--snapshot", required=True); ap.add_argument("--new", required=True)
ap.add_argument("--moves"); ap.add_argument("--apply", action="store_true")
a = ap.parse_args()
snap = json.loads(Path(a.snapshot).read_text())
old_root, old, N, mv = snap["root"], snap["files"], Path(a.new).resolve(), read_moves(a.moves)
dirs = {os.path.dirname(f) for f in old}
dirs |= {d[:i] for d in dirs for i in range(len(d)) if d[i] == "/"}
n = Counter()
for f, (_, t) in old.items():
    q = move(f, mv)
    if q and (N / q).is_file() and (N / q).stat().st_mtime_ns != t:
        n["file times restored"] += 1
        if a.apply:
            os.utime(N / q, ns=(t, t))

SEP = r"(?<![\w./~-])((?:\.\./)*[\w][\w.-]*(?:/[\w.-]+)*/?)"


def rewriter(p_old, p_new):
    def one(m):
        tok = m[1]
        path = os.path.normpath(os.path.join(p_old, tok))
        if "/" not in tok or not (path in old or path in dirs):
            return tok
        q = move(path, mv)
        if not q or (q, p_new) == (path, p_old):
            return tok
        r = os.path.relpath(q, p_new) + ("/" if tok.endswith("/") else "")
        return r

    def fix(x):
        if isinstance(x, str):
            return re.sub(SEP, one, x)
        if isinstance(x, list):
            return [fix(i) for i in x]
        if isinstance(x, dict):
            return {fix(k): fix(v) for k, v in x.items()}
        return x
    return fix


def env_hash(text, pin, deploy, prefix):
    h = hashlib.md5(str(prefix).encode())
    for part in (deploy, pin, text):
        h.update(part or b"")
    return hashlib.md5(h.hexdigest().encode()).hexdigest()


def conda_dir(project):
    f = project / "profiles/default/config.yaml"
    m = re.search(r"^conda-prefix:\s*[\"']?\$PWD/([^\s\"'#]+)", f.read_text(), re.M) if f.is_file() else None
    return (project / (m[1] if m else ".snakemake/conda")).resolve()


unknown, locks = Counter(), {}
for s in [f for f in old if os.path.basename(f) == "Snakefile"]:
    q = move(s, mv)
    if not q or not (N / q).is_file():
        continue
    p_old, p_new = os.path.dirname(s), os.path.dirname(q)
    fix, hashes = rewriter(p_old, p_new), {}
    for y in [f for f in old if f.endswith((".yaml", ".yml"))]:
        z = move(y, mv)
        if not z or not (N / z).is_file():
            continue
        before, now = snap["envs"].get(y, "").encode(), (N / z).read_bytes()
        bare = [[w.split(b"#")[0].rstrip() for w in x.splitlines() if w.split(b"#")[0].strip()] for x in (before, now)]
        extra, ok = {}, before and bare[0] == bare[1]  # only comments may differ
        for e in (".linux-64.pin.txt", ".post-deploy.sh"):
            w, v = y.rsplit(".", 1)[0] + e, Path(str(N / z).rsplit(".", 1)[0] + e)
            extra[e] = v.read_bytes() if v.is_file() else None
            same = (old[w][0] if w in old else None) == (hashlib.sha256(extra[e]).hexdigest() if extra[e] is not None else None)
            if e.endswith("pin.txt") and w not in old and extra[e] is not None:
                new_lock = True
            else:
                new_lock, ok = (False if e.endswith("pin.txt") else new_lock), ok and same
        if ok:
            pin, dep = extra[".linux-64.pin.txt"], extra[".post-deploy.sh"]
            olds = {os.path.normpath(os.path.join(old_root, x, ".snakemake/conda")) for x in (p_old, "")}
            if new_lock:  # a lock added now is accepted only if it lists exactly the packages installed when the records were made
                installed = set()
                for c in olds:
                    inner = hashlib.md5(c.encode())
                    for part in (dep, before):
                        inner.update(part or b"")
                    for d in (N / p_new / ".snakemake/conda", N / ".snakemake/conda"):
                        installed = installed or {x.stem for x in (d / (inner.hexdigest() + "_") / "conda-meta").glob("*.json")}
                locked = {re.sub(r"(\.conda|\.tar\.bz2)$", "", x.split("#")[0].rsplit("/", 1)[-1]) for x in pin.decode().splitlines() if x.startswith("http")}
                if not installed or installed != locked:
                    locks.setdefault(z, False)
                    continue
                locks[z] = True
            for c in olds:
                hashes[env_hash(before, None if new_lock else pin, dep, c)] = env_hash(now, pin, dep, conda_dir(N / p_new))
    meta = N / p_new / ".snakemake/metadata"
    for r in [x for x in meta.rglob("*") if x.is_file()] if meta.is_dir() else []:
        n["run records"] += 1
        rec = json.loads(r.read_text())
        keep = ("conda_env", "software_stack_hash", "job_hash")
        new = {k: (v if k in keep else fix(v)) for k, v in rec.items()}
        if isinstance(new.get("input"), list) and new["input"] != rec["input"]:
            new["input"] = sorted(new["input"])  # Snakemake stores them sorted
        k = rec.get("software_stack_hash")
        if k in hashes:
            new["software_stack_hash"] = hashes[k]
        elif k and k != hashlib.md5().hexdigest() and k not in hashes.values():
            unknown[f"{p_new}: {rec.get('rule')}"] += 1
        if new != rec:
            n["run records updated"] += 1
            if a.apply:
                t = r.stat().st_mtime_ns
                r.write_text(json.dumps(new)); os.utime(r, ns=(t, t))
        try:  # outputs that changed place inside the project have their path in the name of the record
            o = base64.urlsafe_b64decode(r.name + "=" * (-len(r.name) % 4)).decode()
            o_old = os.path.normpath(os.path.join(p_old, o))
            oq = None if os.path.isabs(o) else move(o_old, mv)  # absolute paths ($DATA) are outside the repository: never renamed
            if oq and (oq, p_new) != (o_old, p_old) and os.path.relpath(oq, p_new) != os.path.normpath(o):
                n["run records renamed"] += 1
                if a.apply:
                    r.rename(r.with_name(base64.urlsafe_b64encode(os.path.relpath(oq, p_new).encode()).decode()))
        except (ValueError, UnicodeDecodeError):
            n["records with long names, not checked"] += 1
print(*(f"{k}: {v}" for k, v in n.items()), sep="\n")
for z, same in locks.items():
    print(f"new lock {'equals the installed environment' if same else 'NOT accepted (differs from the installed environment, or none is installed)'}: {z}")
if unknown:
    print("environment hash not recognized (old records, or an edited environment file):", dict(unknown))
if not a.apply:
    print("Nothing was written (use --apply).")
