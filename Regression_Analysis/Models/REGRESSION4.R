library(dplyr)
library(datawizard)
library(sjPlot)

df <- read.csv("final_data_with_depot.csv")

df$CYP2D6_Phenotype <- factor(df$CYP2D6_Phenotype, levels = c(
  "Normal Metabolizer",
  "Intermediate Metabolizer",
  "Poor Metabolizer",
  "Ultrarapid Metabolizer"
))

df$CYP2C19_Phenotype <- factor(df$CYP2C19_Phenotype, levels = c(
  "Normal Metabolizer",
  "Intermediate Metabolizer",
  "Poor Metabolizer",
  "Rapid Metabolizer",
  "Ultrarapid Metabolizer"
))

covariates <- c("Age_at_Interview", "total_cpz_eq", paste0("PC", 1:5, "_y"), "Sex", "Is_Adherent", "Total_PRS_Z")
df <- df %>% datawizard::standardise(select = covariates)

f <- as.formula(paste(
  "global_SAPS ~",
  "CYP2D6_Phenotype + CYP2C19_Phenotype +",
  paste(covariates, collapse = " + ")
))

model <- lm(f, data = df)
summary(model)

tab_model(model, file = "REGRESSION4_Phenotype_SAPS.html")

