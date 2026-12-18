#!/usr/bin/env python3
"""Check the findings of an audit: format, duplicate IDs and counts by agent and severity.

Usage: python3 check_findings.py <repo>/audit/<date>
Reads agents/*/findings.md, writes nothing. Exit code 1 if there is a problem.
"""
import re
import sys
from collections import Counter
from pathlib import Path

SEVERITIES = ["Critical", "High", "Medium", "Low", "Cosmetic"]
REQUIRED = ["Category", "Projects affected", "Location", "Description", "Evidence", "Recommendation"]
REQUIRED_MINOR = ["Location", "Description"]  # Low and Cosmetic findings may be short
START = re.compile(r"^\[([A-Z]{3}-\d{3})\]\s*(.*)$", re.M)


def check(audit):
    problems, counts, seen = [], Counter(), {}
    files = sorted(audit.glob("agents/*/findings.md"))
    if not files:
        problems.append(f"no agents/*/findings.md under {audit}")
    for folder in sorted(p for p in audit.glob("agents/*") if p.is_dir()):
        if not (folder / "findings.md").exists():
            problems.append(f"{folder.name}: findings.md is missing")
    for path in files:
        agent, text = path.parent.name, path.read_text(encoding="utf-8")
        starts = list(START.finditer(text))
        if not starts:
            problems.append(f"{agent}: no finding in the expected format")
        for i, m in enumerate(starts):
            fid, header = m.groups()
            end = starts[i + 1].start() if i + 1 < len(starts) else len(text)
            body = re.split(r"^## ", text[m.end():end], maxsplit=1, flags=re.M)[0]
            if fid in seen:
                problems.append(f"{agent} {fid}: ID already used by {seen[fid]}")
            seen[fid] = agent
            sev = re.search(r"Severity:\s*(\w+)", header)
            if sev and sev.group(1) in SEVERITIES:
                counts[agent, sev.group(1)] += 1
            else:
                problems.append(f"{agent} {fid}: missing or unknown severity")
            if not re.search(r"Confidence:\s*(High|Medium|Low)\b", header):
                problems.append(f"{agent} {fid}: missing or unknown confidence")
            minor = sev and sev.group(1) in ("Low", "Cosmetic")
            # A note in parentheses is allowed before the colon: "Evidence (wg.R): ..."
            missing = [f for f in (REQUIRED_MINOR if minor else REQUIRED)
                       if not re.search(rf"^{f}(?: \([^)]*\))?:\s*\S", body, re.M)]
            if missing:
                problems.append(f"{agent} {fid}: missing {', '.join(missing)}")
    return problems, counts


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    problems, counts = check(Path(sys.argv[1]))
    print("\t".join(["agent", *SEVERITIES, "total"]))
    for agent in sorted({a for a, _ in counts}):
        row = [counts[agent, s] for s in SEVERITIES]
        print("\t".join(map(str, [agent, *row, sum(row)])))
    print(f"\n{len(problems)} problem(s)")
    for p in problems:
        print(f"- {p}")
    return bool(problems)


if __name__ == "__main__":
    sys.exit(main())
