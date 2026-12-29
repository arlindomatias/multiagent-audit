---
name: repo-standardize
description: Restructure a data-analysis repository to the standard layout (standard.md) without changing results. Diagnosis and plan first, changes only after approval. Use when the user asks to standardize or reorganize a repository or project folder, or to check its structure. Independent of repo-audit.
argument-hint: "[check] [repository or project folder]"
---

# Standardize a repository

Moves files, fixes paths and proves that no result changed. Paths below are relative to this skill's folder. It works alone: do not start the
audit agents of `repo-audit`, and do not use subagents unless the user asks.

With `check`, or when the user asks only for a diagnosis, stop after phase 1.

## Rules

1. **Nothing is changed until the user approves the plan.** Approval of the plan covers local changes and commits. Pushing, renaming on
   GitHub, deleting a repository and deleting data are asked for separately, right before doing them.
2. **No analysis is rerun and no result changes**, unless the user chose that in the plan. Every table, figure and data file must be
   byte-identical afterwards. Reports may be rebuilt: the same figures and numbers, with only paths, links and dates changed.
3. This skill changes structure, not science. Report methodological problems and suggest `/repo-audit`; do not fix them here.
4. Not every repository needs the standard. If the type is `none`, explain why in one or two sentences and stop.
5. Decisions recorded in the repository's `CLAUDE.md` win over the standard.
6. If the repository is private or holds unpublished data, nothing from it goes to an external service or a public repository.

## Phase 1: diagnosis (read-only)

1. Read `standard.md`, the README and CLAUDE.md of the repository, and `git status`. Uncommitted work: tell the user, and do not mix it with
   the restructuring.
2. Run `python3 scripts/check_structure.py <repository>`. Confirm the type of each project yourself: the script only looks at files. If the
   type is doubtful, ask. The answer is recorded in `CLAUDE.md` in phase 3 (`Structure: ...`).
3. The script does not see everything. Also check:
   - who uses the paths that would change: code, configs, notebooks (source, text and saved outputs), READMEs, reports, other repositories,
     the personal site and any published link;
   - files that exist only on this computer (`git ls-files -oi --exclude-standard`): they would not come back from git;
   - whether the environments still exist and can be rebuilt;
   - environments that repeat: compare the locks package by package. Equal locks, or one contained in the other, can be shared without changing
     a version. Different versions of an analysis package mean a rerun: that is the user's choice in phase 2;
   - names that would collide after the move, and the size that newly versioned files add to the repository.
4. Report: type, what already follows the standard, what does not, and what would break.

## Phase 2: plan, then stop

A table with each move (from, to, reason) and the edits each one requires. Then the choices that belong to the user, each with a recommendation
(for example: version the tables, keep a folder outside the standard, rerun notebooks). Say what will **not** be done. Save the plan in the
repository's `CLAUDE.md` once it is approved, with a status per stage.

## Phase 3: backup and rehearsal

1. `python3 scripts/snapshot.py save <repository> <backup>/before.json`, a `git bundle` with all branches, and an archive of the files that are
   not in git, including every `.snakemake/metadata`. Restore them in a temporary folder and compare. Keep the backup outside the repository.
2. Write the moves in a tab-separated file (`old<TAB>new`; an empty second column means removed on purpose; the most specific line wins).
3. Do the whole change in a copy first, with the checks of phase 5. Simple cases (a few moves inside one project, nothing that records paths)
   can skip the copy, never the backup.

## Phase 4: change

Work in small commits, on a clean state:

1. `git mv` for versioned files, `mv` for the others. When projects of another repository come in, import them with history
   (`git filter-repo --to-subdirectory-filter` on a clone, then a merge of unrelated histories) and keep a table of old and new commit hashes.
2. Edit paths, configs, `.gitignore`, links and docs. Review the diff line by line: only paths, comments and links.
3. Environments: rename the file together with `name:`. Create a lock from an environment that exists; never write versions from memory.
   Shared ones go to `scripts/envs/`, and each pipeline gets its `profiles/default/config.yaml` (standard.md, section 3). Do this before step 4.
   Check with `snakemake --list-conda-envs --use-conda` that every project points to the root folder.
4. Pipelines, at the final location: `scripts/smk_relocate.py --snapshot before.json --new <repository> --moves moves.tsv` (then `--apply`).
   It keeps Snakemake from scheduling analyses only because files moved, or because the installation folder changed to the shared one.
   Do not use `--touch` to hide a job that is scheduled. One exception: environments that were merged or renamed with the same versions, which the
   script does not recognize. Run `snakemake --touch` once per project, only if "Software environment definition has changed" is the only
   first cause in the dry-run and no output is in `$DATA`. Projects that read the results of others go last.
5. Reports whose paths or links changed: `SNAKEMAKE=<bin>/snakemake scripts/rebuild_reports.sh <repository> [project ...]`.
6. Notebooks: change paths in the source and the text only. Saved outputs are results: keep them. If an output shows a personal path, replace
   only that text. Validate each file as JSON and compare the code cells before and after.

## Phase 5: verification

All of these must pass, and their output is reported as it is:

- `scripts/snapshot.py compare before.json <repository> --moves moves.tsv`: no data changed or missing; every edited file is expected.
- `scripts/check_links.py <repository>`: no broken link.
- Pipelines: `snakemake -n --use-conda` in each project: nothing scheduled.
- Notebooks: every file that a notebook reads exists at the new path. Run the first cells (imports, config) if the environment exists.
- `scripts/check_structure.py <repository>`: what remains is what the user decided to keep.

## Phase 6: publish (ask first)

Say what will be pushed and which published addresses will stop working. After the push, test the published pages and
`scripts/check_links.py <repository> --online`. Update links in other repositories only when the new address already works. Then update
`CLAUDE.md`: status, decisions with dates, location of the backup.

## Lessons

- **The run records (`.snakemake/metadata`) are part of the backup.** They are not in git, and a mistake there makes Snakemake rerun analyses.
  Run `smk_relocate.py` without `--apply` first: with no moves and no new locks, it must report no updated or renamed record.
- A lock added later must be exported from the environment that made the results (`conda list -p <env> --explicit --md5`). If that environment no
  longer exists, the lock comes from a new installation: say so in the README.
- `git clone` gives files arbitrary times milliseconds apart, so Snakemake can schedule a job although nothing changed. Prove it with the commit and
  the times before restoring a date.
- **Never install conda environments in parallel:** it emptied files of the shared package cache, which broke other environments.
- Snakemake includes the folder path in the hash of an environment, so a moved project looks changed although nothing changed.
- A relative `conda-prefix` in a profile is resolved from the profile's folder when that path exists there, so it can point to the project's own
  `.snakemake/conda`. `$PWD/...` avoids it.
- In a shared folder, never run `snakemake --conda-cleanup-envs`: it deletes the environments that the current project does not use. Old
  per-project environments are deleted only after the check of phase 5, and after asking.
- `--touch` changes the date of the results. A report that prints file dates then shows a wrong one: take dates from the log of the rule.
- An environment change can move results that sit near a cutoff. After a rerun chosen by the user, compare the tables by identifier, not by row.
- Building one report makes Snakemake create the environments of every rule; `rebuild_reports.sh` creates only the one needed.
- GitHub redirects a renamed repository but not its Pages site.
- Run one project at a time with `--cores 1` when memory is limited.
- A `CLAUDE.md` that describes the old layout misleads the next session: check each sentence about paths.
