# Unravelling the Cost of Atypical Metabolism: CYP Enzyme Variation and Treatment Response in Schizophrenia

Author: Oliver Watkins
Dissertation submitted for: MSc Applied Bioinformatics, Cardiff University
Supervisors: Isabella Willcocks, Siobhan Lock

## Project Overview

This repository contains the full set of R, Python, and shell scripts used for the analyses in the dissertation titled "Unravelling the Cost of Atypical Metabolism." The study investigates how genetic and functional variations in CYP450 enzymes influence high-cost clinical outcomes in a deeply phenotyped cohort of 522 individuals with schizophrenia from the CardiffCOGS resource.

The scripts are organised to reflect the full analytical workflow, from initial data preparation and cohort definition to the final regression models and generation of figures.

## Software and Package Requirements

The analyses were conducted using the following software and key packages. It is recommended to use the specified versions to ensure reproducibility.

 R: version 4.4.0
 `haven`, `dplyr`, `ggplot2`, `data.table`, `chlorpromazineR`, `sjPlot`
 Python: version 3.9.2
 `PyPGx` v0.20.0, `pandas`
  
 Bioinformatics Tools:
`PLINK` (v1.9 & v2.0)
`PRS-CS`

## Repository Structure and Script Descriptions

### Cohort_Preparation
Scripts for cleaning the raw clinical data and defining the final analytical cohort.

Convert_with_haven.R: Loads raw SPSS data into CSV format.
Create_analysis_Variables.sh: Creates derived `Is_Adherent` and `ADR_Present` variables.
Finalise_Cohort.sh: Applies all inclusion criteria to produce the definitive list of 584 participant IDs.
filter_phenotypes_to_cohort.R: Filters the full clinical dataset down to the final analytical cohort of 522 individuals.

### 02_Genetic_Covariate_Derivation
Scripts for calculating the genetic covariates (PCA and PRS). Due to the sensitive nature of the genotype data, these scripts are provided for methodological transparency.

PCA: Contains scripts for Principal Component Analysis.
submit_pca.sh: Details the PLINK commands for running PCA on the cohort.
plot_pca.R: Generates plots of the principal components.
PR: Contains scripts for Polygenic Risk Score calculation.
submit_prscs.sh: Runs the full PRS-CS pipeline.
submit_merge_prs.sh: Sums per-chromosome scores into a single genome-wide PRS.

### Pharmacogenomic_Profiling
Scripts for calling star alleles and deriving PGx phenotypes for the final cohort.

submit_pypgx_chip_run.sh: Runs the `pypgx run-chip-pipeline` command to infer star alleles and phenotypes.
filter_pypgx_results.sh: Filters the PyPGx outputs to retain only the final cohort of 522 individuals.
calculate_filtered_allele_frequencies.py: Computes and summarises the star allele frequencies for the final cohort.
plot_filtered_phenotypes.R: Generates bar charts of the final phenotype distributions.

### Variable_Derivation
Scripts for creating the final set of predictor and outcome variables used in the regression models.

calculate_cpze.R: Derives chlorpromazine-equivalent (CPZ-eq) doses.
create_depot_variable.R: Derives the binary `current_depot_use` variable.
create_APP_variable.R: Derives the binary Antipsychotic Polypharmacy (APP) variable.
create_atypical_metaboliser_variable.R: Creates the binary atypical metaboliser (PM/UM) variable for CYP2D6/CYP2C19.
calculate_AS_scores.R: Derives the continuous Activity Scores (AS).
label_actionable_interactions.R: Identifies individuals with clinically actionable gene-drug interactions.

### Regression_Analysis
Scripts for the primary statistical analyses and the generation of all final figures.

Models: Contains the R scripts for running each regression analysis.
run_binary_model.R: Analysis 1 (Atypical Metaboliser Status).
run_AS_model.R`: Analysis 2 (Continuous AS).
run_clozapine_subgroup_model.R`: Analysis 3 (Clozapine Subgroup).
run_interaction_model_mod_strong.R`: Analysis 4 (Interaction - Mod/Strong Inhibitors).
run_interaction_model_broad.R`: Analysis 4 (Interaction - Any Inhibitors).
run_PCAS_model.R`: Analysis 5 (PCAS).
Plotting: Contains the R scripts for generating the forest plots for each corresponding analysis.


