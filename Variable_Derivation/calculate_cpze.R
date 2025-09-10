library(chlorpromazineR)
library(dplyr)


pheno <- read.csv("filtered_phenotypes.csv", stringsAsFactors = FALSE)

AP_codes <- c(1:16, 18:29, 87)

depot_codes <- c(6, 8, 10, 16, 22, 29)

med_names <- c(
  "amisulpride", "aripiprazole", "chlorpromazine", "clozapine",
  "flupentixol", "flupentixol", "fluphenazine", "fluphenazine",
  "haloperidol", "haloperidol", "levomepromazine", "olanzapine",
  "pericyazine", "perphenazine", "pimozide", "pipotiazine",
  "prochlorperazine", "promazine", "quetiapine", "risperidone",
  "risperidone", "sertindole", "sulpiride", "thioridazine",
  "trifluoperazine", "zotepine", "zuclopenthixol", "zuclopenthixol",
  "paliperidone"
)

code_to_med <- setNames(med_names, c(1:16, 18:29, 87))

med_columns <- c(
  "Antipsychotic" = "AP_dose",
  "antidepressant" = "AD_dose",
  "Mood_Stabiliser" = "MS_dose",
  "Benzodiazepine" = "Ben_dose",
  "Anticholinergic" = "Anticholinergic_dose",
  "other_medication" = "Other_medication_dose"
)

process_med_column <- function(data, med_col, dose_col, depot_codes) {
  
  temp <- data %>%
    select(Study_ID, med = !!sym(med_col), dose = !!sym(dose_col)) %>%
    filter(med %in% AP_codes, !is.na(dose), dose > 0) %>%
    mutate(
      med_name = code_to_med[as.character(med)],
      route = if_else(med %in% depot_codes, "lai", "oral"),
      daily_dose = if_else(route == "lai", dose / 7, dose),
      q = if_else(route == "lai", 1, NA_real_)
    )
 
  supported <- temp %>% filter(
    (route == "oral" & med_name %in% names(leucht2016$oral)) |
    (route == "lai" & med_name %in% names(leucht2016$lai))
  )
  
  if (nrow(supported) == 0) {
    return(data.frame(Study_ID = character(), cpz_eq = numeric()))
  }
  
  cpz <- to_cpz(
    input_data = supported,
    ap_label = "med_name",
    dose_label = "daily_dose",
    route = "mixed",
    route_label = "route",
    q_label = "q",
    key = leucht2016
  ) %>%
    select(Study_ID, cpz_eq) %>%
 
  
  return(cpz)
}

cpz_results <- lapply(names(med_columns), function(med_col) {
  process_med_column(pheno, med_col, med_columns[[med_col]], depot_codes)
}) %>%
  bind_rows()

total_cpz <- cpz_results %>%
  group_by(Study_ID) %>%
  summarise(total_cpz_eq = sum(cpz_eq, na.rm = TRUE)) %>%
  ungroup()

final_result <- pheno %>%
  select(Study_ID) %>%
  left_join(total_cpz, by = "Study_ID") %>%
  mutate(total_cpz_eq = if_else(is.na(total_cpz_eq), 0, total_cpz_eq))

write.csv(final_result, "cpz_equivalents_output.csv", row.names = FALSE)

print(head(final_result))

