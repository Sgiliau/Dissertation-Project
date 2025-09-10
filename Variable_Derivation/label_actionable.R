library(dplyr)

df <- read.csv("final_merged_phenotype_data.csv")

df$CYP2D6_actionable <- "non_actionable"
df$CYP3A4_actionable <- "non_actionable"


mark_actionable <- function(data, drug_code, gene_col, phenos, actionable_col, drug_name) {    
  data %>%
    mutate(
      !!sym(actionable_col) := ifelse(
        Antipsychotic == drug_code & !!sym(gene_col) %in% phenos,
        paste0(drug_name, "_actionable"),
        !!sym(actionable_col)
      )
    )
}


df <- mark_actionable(df, 2, "CYP2D6_Phenotype", c("Poor Metabolizer"), "CYP2D6_actionable", "Aripiprazole")
df <- mark_actionable(df, 21, "CYP2D6_Phenotype", c("Ultrarapid Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Risperidone")
df <- mark_actionable(df, 9, "CYP2D6_Phenotype", c("Ultrarapid Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Haloperidol")
df <- mark_actionable(df, 10, "CYP2D6_Phenotype", c("Ultrarapid Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Haloperidol")
df <- mark_actionable(df, 15, "CYP2D6_Phenotype", c("Intermediate Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Pimozide")
df <- mark_actionable(df, 28, "CYP2D6_Phenotype", c("Ultrarapid Metabolizer", "Intermediate Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Zuclopenthixol")
df <- mark_actionable(df, 29, "CYP2D6_Phenotype", c("Ultrarapid Metabolizer", "Intermediate Metabolizer", "Poor Metabolizer"), "CYP2D6_actionable", "Zuclopenthixol")
df <- mark_actionable(df, 20, "CYP3A4_Phenotype", c("Poor Metabolizer"), "CYP3A4_actionable", "Quetiapine")


write.csv(df, "final_merged_phenotype_data_actionable.csv", row.names = FALSE)

