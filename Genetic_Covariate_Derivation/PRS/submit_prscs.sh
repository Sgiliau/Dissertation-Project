#!/bin/bash

# SLURM DIRECTIVES
#SBATCH --job-name=COGS_PRS_SCZ
#SBATCH --account=scw1557
#SBATCH --ntasks=1 
#SBATCH --cpus-per-task=1
#SBATCH --time=48:00:00
#SBATCH --mem=16G                    
#SBATCH --array=1-22
#SBATCH --mail-type=ALL
#SBATCH --mail-user=watkinso1@cardiff.ac.uk
#SBATCH --output=logs/prscs_infer_scz_%a.out
#SBATCH --error=logs/prscs_infer_scz_%a.err


echo "Job Started: $(date)"
echo "Job ID: ${SLURM_JOBID}"
echo "Array Task ID: ${SLURM_ARRAY_TASK_ID}"

mkdir -p logs

BASE_DIR="/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis"
VENV_PATH="${BASE_DIR}/PRScs/ve_prscs/bin/activate"
PRSCS_SCRIPT="${BASE_DIR}/PRScs/PRScs.py"
LD_REF_DIR="${BASE_DIR}/ldblk_1kg_eur"
SST_FILE="${BASE_DIR}/daner_PGC_SCZ_w3_90_0518d_odonovan_noCOGS.f.txt" # !!! IMPORTANT: Ensure you have created this .f.txt file using the awk command !!!

PCA_DIR="${BASE_DIR}/pca"
PRSCS_FINAL_OUT_DIR="${BASE_DIR}/output_prscs"
SCORE_FINAL_OUT_DIR="${BASE_DIR}/prs_individual_scores"

mkdir -p "$PRSCS_FINAL_OUT_DIR"
mkdir -p "$SCORE_FINAL_OUT_DIR"

SCRATCH_DIR="/scratch/${USER}/${SLURM_JOBID}_${SLURM_ARRAY_TASK_ID}"
mkdir -p "$SCRATCH_DIR"
cd "$SCRATCH_DIR"

module purge
module load plink/2.0

plink2 \
  --bfile "${PCA_DIR}/COGS.chr${SLURM_ARRAY_TASK_ID}.dose.qc4" \
  --geno 0.95 \
  --mind 0.95 \
  --hwe midp 1e-6 keep-fewhet \
  --make-bed \
  --out "COGS.chr${SLURM_ARRAY_TASK_ID}.dose.qc5" # Output to scratch

if [ $? -ne 0 ]; then
    echo "ERROR: PLINK2 QC failed for chromosome ${SLURM_ARRAY_TASK_ID}." >&2
    exit 1
fi

module purge
module load python/3.9.2
source "$VENV_PATH"

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to activate virtual environment at $VENV_PATH." >&2
    exit 1
fi

python3 "$PRSCS_SCRIPT" \
  --ref_dir="$LD_REF_DIR" \
  --bim_prefix="COGS.chr${SLURM_ARRAY_TASK_ID}.dose.qc5" \
  --sst_file="$SST_FILE" \
  --n_gwas=320404 \
  --chrom=${SLURM_ARRAY_TASK_ID} \
  --phi=1e-2 \
  --n_iter=25000 --n_burnin=10000 \
  --out_dir="prscs_output_chr"

if [ $? -ne 0 ]; then
    echo "ERROR: PRScs inference failed for chromosome ${SLURM_ARRAY_TASK_ID}." >&2
    exit 1
fi
echo "INFO: PRScs inference complete for chromosome ${SLURM_ARRAY_TASK_ID}."

cp "prscs_output_chr_pst_eff_a1_b0.5_phi1e-02_chr${SLURM_ARRAY_TASK_ID}.txt" "${PRSCS_FINAL_OUT_DIR}/schizophrenia_prs_chr${SLURM_ARRAY_TASK_ID}_pst_eff_a1_b0.5_phi1e-02.txt"

deactivate

module purge
module load plink/1.9

PRSCS_WEIGHTS_FILE="prscs_output_chr_pst_eff_a1_b0.5_phi1e-02_chr${SLURM_ARRAY_TASK_ID}.txt"

plink \
  --bfile "COGS.chr${SLURM_ARRAY_TASK_ID}.dose.qc5" \
  --score "$PRSCS_WEIGHTS_FILE" 2 4 6 sum header \
  --maf 0.01 \
  --out "${SCORE_FINAL_OUT_DIR}/schizophrenia_prs_chr${SLURM_ARRAY_TASK_ID}"

if [ $? -ne 0 ]; then
    echo "ERROR: PLINK scoring failed for chromosome ${SLURM_ARRAY_TASK_ID}." >&2
    exit 1
fi
echo "INFO: PLINK scoring complete for chromosome ${SLURM_ARRAY_TASK_ID}."

rm -rf "$SCRATCH_DIR"

