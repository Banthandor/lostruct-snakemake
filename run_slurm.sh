#!/bin/bash -l
#SBATCH --clusters=mindwell
#SBATCH --account=YOUR_ACCOUNT
#SBATCH --partition=batch_graniterapids
#SBATCH --job-name=lostruct
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=72:00:00
#SBATCH --output=lostruct_%j.out
#SBATCH --error=lostruct_%j.err
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:?Submit from project root}"
module load cluster/mindwell/batch_graniterapids
source "${CONDA_SH:-$(conda info --base)/etc/profile.d/conda.sh}"
conda activate lostruct
module load R/4.6.1-gfbf-2026.1
export SLURM_CLUSTERS=mindwell PYTHONNOUSERSITE=1
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export R_LIBS_USER="${R_LIBS_USER_OVERRIDE:-$VSC_DATA/R_libs/4.6.1}"
Rscript --vanilla -e 'library(lostruct); print(packageVersion("lostruct"))'
snakemake --snakefile workflow/Snakefile --profile profiles/slurm --scheduler greedy --jobs 10 --keep-going --use-envmodules --notemp --printshellcmds --default-resources slurm_account="$SLURM_JOB_ACCOUNT" slurm_cluster=mindwell slurm_partition=batch_graniterapids
