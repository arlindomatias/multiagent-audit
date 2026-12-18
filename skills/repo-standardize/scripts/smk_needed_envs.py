"""Snakemake that creates only the conda environments of the jobs that will run (normally it creates those of every rule).
Used by rebuild_reports.sh. Run it with the Python of the environment that has Snakemake (tested with 9.24)."""
from snakemake.cli import main  # must come before snakemake.dag (circular import)
from snakemake.dag import DAG


def create(self, dryrun=False, quiet=False):
    if self.workflow.touch or self.workflow.dryrun:
        return
    for env in {id(j.conda_env): j.conda_env for j in self.needrun_jobs() if j.conda_env}.values():
        env.create(False)


DAG.create_conda_envs = create
main()
