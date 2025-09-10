#!/bin/bash
#SBATCH --job-name=calculate_PCs
#SBATCH --account=scw1557
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --time=16:00:00
#SBATCH --mem=32G
#SBATCH --output=logs/calculate_pcs.out
#SBATCH --error=logs/calculate_pcs.err
#SBATCH --mail-type=ALL
#SBATCH --mail-user=watkinsO1@cardiff.ac.uk

mkdir -p logs

BASE_DIR="/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis"
PCA_INPUT_DIR="${BASE_DIR}/pca"
OUTPUT_DIR="${BASE_DIR}/pca_results"

mkdir -p "$OUTPUT_DIR"

SCRATCH_DIR="/scratch/${USER}/${SLURM_JOBID}_pca"
mkdir -p "$SCRATCH_DIR"
cd "$SCRATCH_DIR"

FILTERED_MERGE_LIST="${SCRATCH_DIR}/merge_list_filtered.txt"
> "$FILTERED_MERGE_LIST"

KEEP_FILE="${BASE_DIR}/keep.txt"

module purge
module load plink/1.9

for i in $(seq 1 22); do
    INPUT_BIM="${PCA_INPUT_DIR}/COGS.chr${i}.dose.qc4.bim"
    INPUT_BFILE="${PCA_INPUT_DIR}/COGS.chr${i}.dose.qc4"
    EXCLUDE_LIST="${SCRATCH_DIR}/ambiguous_snps_chr${i}.exclude"
    FILTERED_BFILE_OUT="COGS.chr${i}.dose.qc4.filtered_ambig"

    awk '($5=="T" && $6=="A") || ($5=="A" && $6=="T") || \
         ($5=="G" && $6=="C") || ($5=="C" && $6=="G") {print $2}' \
         "$INPUT_BIM" > "$EXCLUDE_LIST"

    if [ -s "$EXCLUDE_LIST" ]; then
        plink \
          --bfile "$INPUT_BFILE" \
          --exclude "$EXCLUDE_LIST" \
          --keep "$KEEP_FILE" \
          --make-bed \
          --out "$FILTERED_BFILE_OUT"
    else
        # If no ambiguous SNPs, just copy files and filter samples
        plink \
          --bfile "$INPUT_BFILE" \
          --keep "$KEEP_FILE" \
          --make-bed \
          --out "$FILTERED_BFILE_OUT"
    fi

    if [ $? -ne 0 ]; then exit 1; fi
done

module purge
module load plink/1.9

plink \
  --merge-list "$FILTERED_MERGE_LIST" \
  --keep "$KEEP_FILE" \
  --make-bed \
  --out "COGS_genome_wide_qc4_filtered"

if [ $? -ne 0 ]; then exit 1; fi

module purge
module load plink/1.9

INPUT_BFILE="COGS_genome_wide_qc4_filtered"
PRUNED_BFILE="COGS_genome_wide_qc4_pruned"

plink \
  --bfile "$INPUT_BFILE" \
  --geno 0.02 \
  --mind 0.02 \
  --maf 0.05 \
  --hwe 1e-6 \
  --indep-pairwise 50 5 0.2 \
  --out "plink_pruning"

if [ $? -ne 0 ]; then exit 1; fi

plink \
  --bfile "$INPUT_BFILE" \
  --extract "plink_pruning.prune.in" \
  --make-bed \
  --out "$PRUNED_BFILE"

if [ $? -ne 0 ]; then exit 1; fi

module purge
module load plink/1.9

plink \
  --bfile "$PRUNED_BFILE" \
  --pca 20 header tabs \
  --out "cogs_pca_results"

if [ $? -ne 0 ]; then exit 1; fi

cp "cogs_pca_results.eigenvec" "${OUTPUT_DIR}/cogs_pca_results.eigenvec"
cp "cogs_pca_results.eigenval" "${OUTPUT_DIR}/cogs_pca_results.eigenval"

rm -rf "$SCRATCH_DIR"

