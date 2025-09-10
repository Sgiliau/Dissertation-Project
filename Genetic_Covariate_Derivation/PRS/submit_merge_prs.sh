#!/bin/bash

# SLURM DIRECTIVES
#SBATCH --job-name=merge_PRS_scores 
#SBATCH --account=scw1557
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --mem=8G
#SBATCH --output=logs/merge_prs.out
#SBATCH --error=logs/merge_prs.err

BASE_DIR="/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis"
PRS_INDIVIDUAL_SCORES_DIR="${BASE_DIR}/prs_individual_scores"
MERGED_PRS_OUTPUT_DIR="${BASE_DIR}/merged_prs_output"

mkdir -p "$MERGED_PRS_OUTPUT_DIR"
mkdir -p "${BASE_DIR}/logs" 


head -n 1 "${PRS_INDIVIDUAL_SCORES_DIR}/schizophrenia_prs_chr1.profile" | awk -v OFS='\t' '{print $1, $2, "SCORESUM_TOTAL"}' > "${MERGED_PRS_OUTPUT_DIR}/schizophrenia_prs_merged.profile"
awk -v OFS='\t' 'NR > 1 {print $1, $2, $6}' "${PRS_INDIVIDUAL_SCORES_DIR}/schizophrenia_prs_chr1.profile" > "${MERGED_PRS_OUTPUT_DIR}/temp_scores.txt"

for i in $(seq 2 22); do
    awk -v OFS='\t' 'NR > 1 {print $1, $2, $6}' "${PRS_INDIVIDUAL_SCORES_DIR}/schizophrenia_prs_chr${i}.profile" > "${MERGED_PRS_OUTPUT_DIR}/current_chr_scores.txt"

    join -t $'\t' -1 1 -2 1 "${MERGED_PRS_OUTPUT_DIR}/temp_scores.txt" "${MERGED_PRS_OUTPUT_DIR}/current_chr_scores.txt" | \
    awk -v OFS='\t' '{print $1, $2, $3+$4}' > "${MERGED_PRS_OUTPUT_DIR}/new_temp_scores.txt"

    mv "${MERGED_PRS_OUTPUT_DIR}/new_temp_scores.txt" "${MERGED_PRS_OUTPUT_DIR}/temp_scores.txt"
done

cat "${MERGED_PRS_OUTPUT_DIR}/temp_scores.txt" >> "${MERGED_PRS_OUTPUT_DIR}/schizophrenia_prs_merged.profile"

rm "${MERGED_PRS_OUTPUT_DIR}/temp_scores.txt" "${MERGED_PRS_OUTPUT_DIR}/current_chr_scores.txt"


