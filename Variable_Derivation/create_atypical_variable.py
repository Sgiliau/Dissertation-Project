import pandas as pd
import glob
import os

GENES = ["CYP1A2", "CYP2D6", "CYP2C19", "CYP3A4", "CYP3A5"]
BASE_RESULTS_DIR = "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pypgx_results"

atypical_status = {}

print("Starting processing for atypical metaboliser variable...")

for gene in GENES:
    print(f"Processing phenotypes for '{gene}' to create atypical status...")

    phenotype_file = os.path.join(BASE_RESULTS_DIR, f"{gene}.tsv")

    if not os.path.exists(phenotype_file):
        print(f"Warning: Consolidated '{gene}.tsv' not found at expected path: {phenotype_file}. Skipping atypical status for this gene.")
        continue

        try:
        
        df_pheno = pd.read_csv(phenotype_file, sep='\t', header=None, skiprows=1)
    except Exception as e:
        print(f"Error reading {phenotype_file}: {e}. Skipping gene {gene}.")
        continue

    if df_pheno.empty or df_pheno.shape[1] < 3:
        print(f"Warning: Data for {gene} in {phenotype_file} is empty or has fewer than 3 columns after skipping header. Skipping atypical status for this gene.")
        continue

    df_pheno.columns = ['Sample', 'Genotype_Col_Ignored', 'Phenotype', 'Haplotype1', 'Haplotype2', 'AlternativePhase', 'VariantData', 'CNV']

    df_pheno = df_pheno[['Sample', 'Phenotype']]
   
    df_pheno['Phenotype'] = df_pheno['Phenotype'].str.strip()

    df_pheno['atypical_status'] = df_pheno['Phenotype'].apply(
        lambda x: 1 if x in ['Ultrarapid Metabolizer', 'Poor Metabolizer'] else 0
    )

    for index, row in df_pheno.iterrows():
        sample_id = row['Sample']
        if sample_id not in atypical_status:
            atypical_status[sample_id] = {}
        atypical_status[sample_id][f'{gene}_Atypical'] = row['atypical_status']

if not atypical_status:
    print("\nNo atypical status data could be processed for any gene. Output file will not be created.")
else:
    df_atypical = pd.DataFrame.from_dict(atypical_status, orient='index')
    df_atypical.index.name = 'IID'
    df_atypical.reset_index(inplace=True)

    print("\nPreview of Atypical Metaboliser Variable:")
    print(df_atypical.head())

    output_filepath = os.path.join(BASE_RESULTS_DIR, "pypgx_atypical_metaboliser_status.tsv")
    df_atypical.to_csv(output_filepath, sep='\t', index=False)
    print(f"\nAtypical metaboliser status saved to: {output_filepath}")

print("\nPython script for atypical variable complete.")
