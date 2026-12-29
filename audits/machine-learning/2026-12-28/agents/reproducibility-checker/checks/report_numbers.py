#!/usr/bin/env python3
# Run from the repository root: python3 -B <this file>
# Every decimal with >= 3 places in the visible text of each report.html must be a rounding of a
# value in that project's results/*.tsv or reports/*.json, or of a config.yaml value.
# Expected output: one line per project with the count checked and the unmatched numbers (if any).
import glob, html, re
for p in ["brca_tumor_normal_classification", "multiclass_cancer_classification"]:
    t = open(f"{p}/reports/report.html", encoding="utf-8").read()
    t = re.sub(r"(?s)<(script|style|pre|code|svg)\b.*?</\1>", " ", t)
    t = html.unescape(re.sub(r"<[^>]+>", " ", t))
    nums = re.findall(r"(?<![\w.])-?\d+\.\d{3,}(?![\w.])", t)
    values = []
    for f in glob.glob(f"{p}/results/**/*.tsv", recursive=True) + glob.glob(f"{p}/reports/*.json") + [f"{p}/config.yaml"]:
        values += [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?(?:[eE]-?\d+)?", open(f).read())]
    cache = {}
    bad = []
    for n in nums:
        d = len(n.split(".")[1])
        if d not in cache:
            cache[d] = {f"{v:.{d}f}" for v in values}
        if n not in cache[d]:
            bad.append(n)
    print(p, "checked", len(nums), "unmatched", sorted(set(bad)))
