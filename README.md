# LoStruct on SLURM
Standalone hard-called diploid VCF/BCF workflow. No genotype likelihood analysis.

## Setup
R is provided by the HPC module, not Conda. Create the Python/bcftools environment:

    git clone https://github.com/Banthandor/lostruct-snakemake.git
    cd lostruct-snakemake
    mamba env create -f environment.yaml
    conda activate lostruct
    module load R/4.6.1-gfbf-2026.1
    export R_LIBS_USER="$VSC_DATA/R_libs/4.6.1"
    Rscript --vanilla -e 'install.packages("devtools");library(devtools);install.packages("data.table");devtools::install_github("petrelharp/local_pca/lostruct")'

Assumes lostruct and its R dependencies are installed for the module. If needed, install separately using module R, not Conda R. Set R_LIBS_USER_OVERRIDE before submitting if packages are stored elsewhere. The installed package version is recorded in the MDS session file; its commit is not pinned.

Edit config/config.yaml and profiles/slurm/config.yaml. The default outdir is `$VSC_SCRATCH/lostruct/results/run1`. The Snakefile expands environment variables and rejects unresolved variables. Set a unique run directory per analysis. If VSC_SCRATCH is not defined, set it or specify an explicit outdir. All analysis outputs and retained intermediates go there; controller logs and .snakemake metadata remain in the project directory. From the project root:

    export SLURM_CLUSTERS=mindwell
    snakemake --profile profiles/slurm --use-envmodules -n
    sbatch -M mindwell run_slurm.sh

Run from the login node as permitted by site policy. Use only diploid biallelic GT input, with samples already selected and sorted genomic coordinates. Input is converted to a retained indexed BCF, then filtered per chromosome. The original source is unchanged. For very large inputs this retained copy requires additional scratch space. Chromosome order follows config. Nonoverlapping SNP windows use official lostruct functions vcf_windower, eigen_windows and pc_dist. Invalid PCA windows are excluded; MDS is genome-wide. Dense distance calculation scales quadratically in window count; max_windows is a guard, not a guarantee of available memory. Outputs include window ranges, MDS scores, PDF diagnostics and R session details. No automated inversion calls. This initial project has not been executed on HPC; check package API compatibility and run on a small dataset before production.

Cite Li & Ralph (2019), Genetics 211:289–304, doi:10.1534/genetics.118.301747.

## SLURM controller
Edit the account in both run_slurm.sh and profiles/slurm/config.yaml. From the project root, submit with `sbatch -M mindwell run_slurm.sh`. For a dry run, activate the environment, load the R and cluster modules and run `snakemake --profile profiles/slurm --use-envmodules -n`. All intermediate BCFs, indexes and local PCA RDS files are retained. The controller assumes the KU Leuven cluster module and an initialized Conda installation (or set CONDA_SH to the absolute path of conda.sh). Check local policy on controller jobs.
