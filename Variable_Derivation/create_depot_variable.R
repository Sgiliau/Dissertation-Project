df <- read.csv('PCAS.csv', stringsAsFactors = FALSE)


depot_codes <- c("6", "8", "10", "16", "22", "29", "87")

med_columns_to_search <- c(
  'Antipsychotic', 
  'antidepressant', 
  'Mood_Stabiliser',
  'Benzodiazepine', 
  'Anticholinergic', 
  'other_medication'
)

med_columns_to_search <- med_columns_to_search[med_columns_to_search %in% names(df)]

is_on_depot <- function(patient_med_codes, depot_codes_list) {
  as.numeric(any(na.omit(patient_med_codes) %in% depot_codes_list))
}

df$current_depot_use <- apply(df[med_columns_to_search], 1, is_on_depot, depot_codes_list = depot_codes)



cat(" Counts for Current Depot Use \n")
cat("0 = Not on a depot, 1 = Currently on a depot\n\n")
print(table(df$current_depot_use))

write.csv(df, "final_data_with_depot.csv", row.names = FALSE)


