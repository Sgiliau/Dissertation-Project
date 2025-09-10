#!/bin/bash

set -e
set -o pipefail

INPUT_FILE="cogs_data_from_haven.csv"
OUTPUT_FILE="final_analysis_phenotypes.csv"

awk -F',' '

  BEGIN {
    FS=OFS=","
  }

  NR==1 {
    print $0, "Is_Adherent", "ADR_Present";
    next
  }

  
  {
        is_adherent = 0;
    
    
    if ($79+0 == 4 || $79+0 == 5) {
      is_adherent = 1;
    }

    
    adr_present = 0;
       
        if ($89 != "") {
      adr_present = 1;
    }
    
    if ($627+0 > 0) {
      adr_present = 1;
    }

    if ($628+0 > 0) {
      adr_present = 1;
    }

    print $0, is_adherent, adr_present;
  }
' "$INPUT_FILE" > "$OUTPUT_FILE"
