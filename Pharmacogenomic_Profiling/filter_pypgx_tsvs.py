import pandas as pd
import os
import sys

BASE_DIR = "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis"
FULL_PYPGX_RESULTS_DIR = os.path.join(BASE_DIR, "pypgx_results")
FILTERED_PYPGX_RESULTS_DIR = os.path.join(BASE_DIR, "pypgx_results_filtered_584") 
COHORT_ID_FILE = "/home/c.c24101646/Home/Dissertation/Data2/Cohort/final_cohort_IDs.txt"

def load_ids_from_txt(filepath):
    ids = set()
    if not os.path.exists(filepath):
        print(f"Error: Cohort ID file not found at {filepath}", file=sys.stderr)
        sys.exit(1)
    with open(filepath, 'r') as f:
        for line in f:
            cleaned_line = line.strip()
            if not cleaned_line: 
                continue
            
                     
            parts = cleaned_line.split()
            if not parts: # Should not happen if cleaned_line is not empty, but safety check
                continue

             extracted_id_part = parts[-1]
           
            extracted_id = extracted_id_part.strip().strip('"')

            if extracted_id:
                ids.add(extracted_id)
    return ids


os.makedirs(FILTERED_PYPGX_RESULTS_DIR, exist_ok=True)

if not os.path.exists(COHORT_ID_FILE):
    print(f"Error: Cohort ID file not found at {COHORT_ID_FILE}", file=sys.stderr)
    sys.exit(1)

allowed_ids = load_ids_from_txt(COHORT_ID_FILE)

if not allowed_ids:
    print("Warning: No IDs loaded from cohort file. All results will be empty.", file=sys.stderr)

GENES = ["CYP1A2", "CYP2D6", "CYP2C19", "CYP3A4", "CYP3A5"]

for gene in GENES:
    input_tsv_path = os.path.join(FULL_PYPGX_RESULTS_DIR, f"{gene}.tsv")
    output_tsv_path = os.path.join(FILTERED_PYPGX_RESULTS_DIR, f"{gene}.tsv")

    if not os.path.exists(input_tsv_path):
        print(f"Warning: Input TSV not found for {gene} at {input_tsv_path}. Skipping.", file=sys.stderr)
        continue

    try:
        df = pd.read_csv(input_tsv_path, sep='\t')

        SAMPLE_ID_COLUMN = 'Unnamed: 0'
        if SAMPLE_ID_COLUMN not in df.columns:
            print(f"Error: '{SAMPLE_ID_COLUMN}' column not found in {gene}.tsv. Available columns: {df.columns.tolist()}", file=sys.stderr)
            continue

        initial_rows = len(df)
        df_filtered = df[df[SAMPLE_ID_COLUMN].astype(str).str.strip().isin(allowed_ids)].copy() 
        filtered_rows = len(df_filtered)

            if filtered_rows > 0:
            df_filtered.to_csv(output_tsv_path, sep='\t', index=False)
            print(f"  Filtered data saved to: {output_tsv_path}")
        else:
            print(f"  No matching samples found for {gene}.tsv. An empty file with headers might be created.")
           
            if not df.empty:
                 df.head(0).to_csv(output_tsv_path, sep='\t', index=False)
            else:
                 print(f"  Input file {gene}.tsv was empty, no output generated.")


    except Exception as e:
        print(f"Error processing {gene}.tsv: {e}", file=sys.stderr)
        continue

print("\n Post-PyPGx filtering complete")
