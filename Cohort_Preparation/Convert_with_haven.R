suppressPackageStartupMessages(library(haven))

input_file <- "cogs_data.sav"
output_file <- "cogs_data_from_haven.csv"

my_data <- read_sav(input_file)

write.csv(my_data, output_file, row.names = FALSE, na = "")
