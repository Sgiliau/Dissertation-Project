#!/bin/bash

# SLURM DIRECTIVES
#SBATCH --job-name=pypgx_chip_run
#SBATCH --account=scw1557
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --time=24:00:00
#SBATCH --mem=32G
#SBATCH --output=logs/pypgx_chip_run.out
#SBATCH --error=logs/pypgx_chip_run.err
#SBATCH --mail-type=ALL
#SBATCH --mail-user=watkinso1@cardiff.ac.uk

set -e
set -o pipefail

BASE_DIR="/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis"
mkdir -p "${BASE_DIR}/logs" # Ensure logs directory exists

GENES="CYP1A2 CYP2D6 CYP2C19 CYP3A4 CYP3A5"

declare -A GENE_CHROMS
GENE_CHROMS["CYP1A2"]="chr15"
GENE_CHROMS["CYP2D6"]="chr22"
GENE_CHROMS["CYP2C19"]="chr10"
GENE_CHROMS["CYP3A4"]="chr7"
GENE_CHROMS["CYP3A5"]="chr7"

VCF_DIR="${BASE_DIR}/pgx"

UNIFIED_PYPGX_OUTPUT_DIR="${BASE_DIR}/pypgx_results"
mkdir -p "$UNIFIED_PYPGX_OUTPUT_DIR"

PYPGX_MASTER_OUTPUT_DIR="${UNIFIED_PYPGX_OUTPUT_DIR}"
CENTRALISED_TSV_DIR="${UNIFIED_PYPGX_OUTPUT_DIR}"

module purge
module load anaconda/2024.02

CONDA_BASE_DIR="/apps/languages/anaconda/2024.02"
CONDA_SH_PATH="${CONDA_BASE_DIR}/etc/profile.d/conda.sh"

if [ ! -f "$CONDA_SH_PATH" ]; then
    echo "ERROR: conda.sh not found at $CONDA_SH_PATH. Please check Anaconda installation or path." >&2
    exit 1
fi

source "$CONDA_SH_PATH"

conda activate pypgx_env

for GENE in $GENES; do
        CHROM="${GENE_CHROMS[$GENE]}"
    if [ -z "$CHROM" ]; then
        echo "Error: Chromosome not defined for gene $GENE. Skipping this gene."
        continue
    fi

    CURRENT_VCF="${VCF_DIR}/COGS.${CHROM}.dose.qc.vcf.gz"
    if [ ! -f "$CURRENT_VCF" ]; then
echo "Error: VCF file not found for gene $GENE at $CURRENT_VCF.        
        continue
    fi

    TEMP_PIPELINE_DIR="${GENE}-pipeline"
    FINAL_PIPELINE_DEST="${UNIFIED_PYPGX_OUTPUT_DIR}/${TEMP_PIPELINE_DIR}"
    
    if [ -d "$FINAL_PIPELINE_DEST" ]; then
        echo "  Removing existing output directory: $FINAL_PIPELINE_DEST"
        rm -rf "$FINAL_PIPELINE_DEST"
    fi

        pypgx run-chip-pipeline \
        "$GENE" \
        "$TEMP_PIPELINE_DIR" \
        "$CURRENT_VCF"

        mv "$TEMP_PIPELINE_DIR" "${FINAL_PIPELINE_DEST}"

    CURRENT_GENE_OUTPUT_DIR="${FINAL_PIPELINE_DEST}"

    if [ -f "${CURRENT_GENE_OUTPUT_DIR}/results.zip" ]; then
        echo "  Unzipping results.zip for $GENE..."
        unzip -q "${CURRENT_GENE_OUTPUT_DIR}/results.zip" -d "${CURRENT_GENE_OUTPUT_DIR}"
    else
        echo "  results.zip not found for gene $GENE."
        continue
    fi

    DATA_TSV_FILE=$(find "${CURRENT_GENE_OUTPUT_DIR}" -name "data.tsv" -print -quit)

    if [ -z "$DATA_TSV_FILE" ]; then
        echo "  Error: data.tsv not found within unzipped results for gene $GENE. Skipping data collection for this gene."
    else
        echo "  Copying ${DATA_TSV_FILE} to ${CENTRALISED_TSV_DIR}/${GENE}.tsv"
        cp "$DATA_TSV_FILE" "${CENTRALISED_TSV_DIR}/${GENE}.tsv"
        echo "  Successfully processed $GENE"
    fi
    echo
done

