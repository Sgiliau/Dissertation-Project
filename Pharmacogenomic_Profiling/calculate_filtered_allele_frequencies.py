import pandas as pd
import os



pypgx_results_dir = "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pypgx_results_filtered_522_final/"

output_dir = "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pypgx_summaries_filtered_522_final/"

output_file_name = "cyp_allele_frequencies_filtered_522_final.txt" 

cyp_genes = ['CYP1A2', 'CYP2D6', 'CYP2C19', 'CYP3A4', 'CYP3A5']
output_file_path = os.path.join(output_dir, output_file_name)

os.makedirs(os.path.dirname(output_file_path), exist_ok=True)

with open(output_file_path, 'w') as outfile:
    outfile.write("CYP Allele Frequencies for FILTERED COHIRT (522 Final) \n")

    for gene in cyp_genes:
        file_path = os.path.join(pypgx_results_dir, f"{gene}.tsv")

        try:
            df_gene = pd.read_csv(file_path, sep='\t', low_memory=False)

            if 'Haplotype1' not in df_gene.columns or 'Haplotype2' not in df_gene.columns:
                msg = f"  Warning: 'Haplotype1' or 'Haplotype2' columns not found in {gene}.tsv. Skipping this gene.\n"
                msg += f"  Available columns: {df_gene.columns.tolist()}\n\n"
                outfile.write(msg)
                print(msg)
                continue

            all_haplotypes = pd.concat([df_gene['Haplotype1'], df_gene['Haplotype2']]).dropna()

            cleaned_haplotypes = []
            for h in all_haplotypes:
                first_allele = str(h).strip('; ').split(';')[0].strip()
                if first_allele:
                    cleaned_haplotypes.append(first_allele)

            cleaned_haplotypes_series = pd.Series(cleaned_haplotypes)

            allele_counts = cleaned_haplotypes_series.value_counts()
            total_alleles = len(cleaned_haplotypes_series)

            if total_alleles == 0:
                msg = f"  No valid haplotype calls found for {gene} after cleaning. Skipping frequency calculation.\n\n"
                outfile.write(msg)
                print(msg)
                continue

            allele_frequencies = (allele_counts / total_alleles) * 100

            outfile.write(f"  Total alleles counted: {total_alleles}\n")
            outfile.write("  Allele Frequencies (%):\n\n")
            outfile.write(allele_frequencies.to_string())
            outfile.write("\n\n")

        except FileNotFoundError:
            msg = f"  Error: {gene}.tsv not found at {file_path}. Skipping this gene.\n\n"
            outfile.write(msg)
            print(msg)
        except Exception as e:
            msg = f"  An error occurred while processing {gene}: {e}\n\n"
            outfile.write(msg)
            print(msg)

    outfile.write("Allele frequency calculation for FILTERED DATA complete for all specified genes. \n")

print("Allele frequency calculation complete for filtered data. Results saved to file.")
