#!/bin/bash

set -e
set -o pipefail

INPUT_FILE="final_analysis_phenotypes.csv"
OUTPUT_ID_LIST="final_cohort_IDs.txt"

awk -F',' '
  NR > 1 && \
  $984 == 1 && \
  $901 == 1 && \
  $76 != "" && $76 > 0 && \
  $77 != "" && \
  $17 != "" && ($18+0==1 || $18+0==2) && \
  $(NF-1) != "" && \
  $981 != "" && \
  $980 != "" && \
  $795 != "" && \
  $108 != "" && \
  $112 != "" && \
  $NF != "" \
  {
    print $1, $2
  }
' "$INPUT_FILE" > "$OUTPUT_ID_LIST"


num_final=$(wc -l < "$OUTPUT_ID_LIST")
echo "Final Sample Size: $num_final participants"
