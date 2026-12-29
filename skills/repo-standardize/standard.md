# Repository standard

Layout of the data-analysis repositories. Reference implementation:
[omics-analyses/bulk-rna-seq](https://github.com/arlindomatias/omics-analyses/tree/main/bulk-rna-seq).

## 1. Types

The standard depends on the type of each **project** (a folder with one analysis). One repository can hold projects of different types.

| Type | How to recognize it | What applies |
|---|---|---|
| `pipeline` | Has a `Snakefile`, or scripts that run in sequence | Sections 2, 3 and 5 |
| `notebook` | The analysis is in notebooks | Sections 2, 4 and 5 |
| `none` | Not a data analysis: website, tool, profile, notes, personal projects | Nothing. Say why and stop |

Position of the projects:

- **Several projects:** one folder each. Shared code in the repository-level `scripts/<role>/`.
- **Several data types:** one folder per type, with its projects inside (`<type>/<project>/`).
- **One project at the repository root:** the folders of section 2 go directly in the root. Do not create an extra level.

The user's decision wins over the detection. It is recorded in the `CLAUDE.md` of the repository, on a line such as
`Structure: none (website)`, `Structure: notebook` or `Structure: pipeline`, so it is not asked again.

## 2. Folders of a project (every type)

| Folder | Contents | Not allowed |
|---|---|---|
| `data/` | Inputs (tables, metadata, sample sheets), intermediate objects (`.rds`, `.h5ad`; git-ignored), small reference files | Heavy files in git |
| `results/` | Final results as **tables only** (`.csv`, `.tsv`, also `.gz`), including QC summaries | Plots, HTML, R or Python objects |
| `plots/` | All figures (`.png`, `.pdf`, `.svg`) | Tables |
| `envs/` | Conda environments used only by this project, and their locks. Not needed when every environment is shared (section 3) | |
| `reports/` | Pipelines: `report.html`, tool reports, session information | Report sources |

- Other folders (`logs/`, `cache/`, `config/`) are allowed when needed. Downloaded annotation goes to `cache/`.
- Tables and plots are versioned. `*.rds`, `*.h5ad`, `cache/` and `logs/` are git-ignored. `CLAUDE.md` is versioned: never put it in `.gitignore`. Empty required folders keep a `.gitkeep`.
- **Heavy files never go into git** (reads, alignments, genomes, indices, raw instrument files, large downloads). They live in
  `$DATA/<dataset>/`, and the path is read from the environment, never hard-coded.
- No personal paths, secrets or credentials in versioned files, including notebook outputs.

## 3. Pipeline projects

- Snakemake, one complete `Snakefile` per project, no shared `.smk`. New steps are rules, not scripts run by hand. Every rule has a
  `log:` in `logs/`.
- **Scripts live in the repository-level `scripts/<role>/`** and are called with relative paths. They contain nothing specific to a dataset:
  inputs, groups, covariates, filters, cutoffs and seed are in the project's `config.yaml`. A repository whose only project is in the
  root keeps them in `scripts/`.
- **Report:** rule `report` (environment `report`) runs `scripts/<role>/report.py`, which reads `plots/` and `results/` and writes
  `reports/report.html` with the shared `scripts/html_report.py`. It explains the whole analysis, takes its numbers from the tables, links to
  the reports of related projects and ends with `Report.appendix()`. It is in `rule all` and has the figures as inputs.
- **Shared environments:** an environment used by two or more projects is defined once, in the repository-level `scripts/envs/`, with its lock.
  `report` always is. Projects call it with a relative path (`../../scripts/envs/report.yaml`). `envs/` keeps only what is specific to the project.
- **One installation folder:** in a repository with several pipelines, all of them install environments in `.snakemake/conda` of the repository
  root. Each project has a versioned `profiles/default/config.yaml`, which Snakemake reads by itself:

  ```yaml
  # Conda environments are shared by all projects of the repository.
  # Keep $PWD: Snakemake would resolve a bare relative path from this folder.
  conda-prefix: $PWD/../../.snakemake/conda
  ```

  The number of `../` depends on the depth of the project. A single project in the root needs no profile.
- Plot code is wrapped in `# <figure name="<plot file stem>">` ... `# </figure>`, so the report can show it.
- Reports are published with GitHub Pages (branch `main`, root, `.nojekyll`) and committed with the results they describe.

## 4. Notebook projects

**Self-contained, without a pipeline:** no `Snakefile`, no report rule, and nothing outside the project folder is needed to run it.

| Path | Contents |
|---|---|
| `notebooks/` | Numbered notebooks (`01_<step>.ipynb`). Each one reads what the previous one wrote and runs from top to bottom |
| `config.yaml` | Every parameter and path |
| `scripts/` | Helper functions used by the notebooks, **inside the project** |
| `data/`, `results/`, `plots/`, `envs/` | As in section 2. All environments are here, none outside the project |

- `reports/` is not required: the executed notebooks and the README are the report. Versioned notebooks keep their outputs, all of them
  from the same run.
- Do not convert notebooks to Snakemake, or move their helpers to the repository-level `scripts/`, unless the user asks.

## 5. Environments and documentation

- `<name>.yaml` contains `name: <name>` and pinned versions. Its lock is `<name>.linux-64.pin.txt`, in the same folder. Both are updated together.
- Projects use the same package versions whenever possible. Before creating an environment, check whether a shared one already has the packages.
- `README.md` in the root (projects, datasets, methods) and in each project (data, steps, how to run, results).
- `CLAUDE.md` (versioned, so no personal paths or secrets): project table, how to run, decisions with dates, current results.
- Files are written in English.
