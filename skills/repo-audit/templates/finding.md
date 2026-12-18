# Finding format

Each agent writes `findings.md`, most severe first. One blank line separates findings. Fields, in this order:

```
[COD-001] Agent: A1 | Severity: High | Confidence: High
Category: bug | data | method | interpretation | reproducibility | visual | docs
Projects affected: <projects, and shared scripts that spread the problem>
Location: <file:line, table column, figure or report section>
Description: <what is wrong and why it matters, in plain words>
Evidence: <numbers, command or check script that shows it>
Recommendation: <smallest change that solves it>
Related: <other finding IDs, optional>
```

| Prefix | Agent |
|---|---|
| COD | A1 code and pipeline |
| DAT | A2 data and metadata |
| SCI | A3 science and statistics |
| VIS | A4 figures and reports |
| REP | A5 reproducibility |

Low and Cosmetic findings may be short: the header line, Location and Description are enough.

When a role is split, number the second agent from 101, the third from 201.

| Severity | Meaning |
|---|---|
| Critical | Invalidates a result or conclusion that is currently published |
| High | Materially distorts results, misleads the reader of a report, or blocks reproduction |
| Medium | Affects robustness or interpretation without reversing conclusions |
| Low | Maintainability, documentation, good practice |
| Cosmetic | Form only |

Confidence (High, Medium, Low) is about the evidence, not the importance. If the observation is certain and the
cause is not, say so in the Description.

End the file with:
- `## Checks that found no problem`: what was checked and how;
- `## Not checked`: what was out of reach and why;
- `## Hand-offs`: questions for another agent, by name.

Check scripts go to `checks/`, with a header comment giving the folder to run them from and the expected output.
