library(dplyr)
library(tidyr)

pheno <- read.csv("filtered_phenotypes.csv", stringsAsFactors = FALSE)

AP_codes <- c(1:16, 18:29, 87) 

med_code_columns_to_check <- c(
  "Antipsychotic",
  "antidepressant",
  "Mood_Stabiliser",
  "Benzodiazepine",
  "Anticholinergic",
  "other_medication"
)

long_meds_data <- pheno %>%
  select(Study_ID, all_of(med_code_columns_to_check)) %>%
  pivot_longer(
    cols = all_of(med_code_columns_to_check),
    names_to = "med_category",
    values_to = "med_code"
  ) %>%
  filter(!is.na(med_code), med_code %in% AP_codes) %>%
  group_by(Study_ID) %>%
  summarise(
    num_unique_antipsychotics = n_distinct(med_code),
    .groups = 'drop'
  )

pheno_with_app <- pheno %>%
  left_join(long_meds_data, by = "Study_ID") %>%
  mutate(
    num_unique_antipsychotics = if_else(is.na(num_unique_antipsychotics), 0L, num_unique_antipsychotics),
    APP = if_else(num_unique_antipsychotics > 1, 1, 0)
  )

app_variable_output <- pheno_with_app %>%
  select(Study_ID, num_unique_antipsychotics, APP)

cat("Preview of the new Antipsychotic Polypharmacy (APP) variable:\n")
print(head(app_variable_output))

write.csv(app_variable_output, "antipsychotic_polypharmacy.csv", row.names = FALSE)
