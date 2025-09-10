ids <- read.table("final_cohort_IDs.txt", header = FALSE, stringsAsFactors = FALSE)
colnames(ids) <- "Study_ID"

phenos <- read.csv("final_analysis_phenotypes.csv", stringsAsFactors = FALSE)

merged <- phenos[phenos$Study_ID %in% ids$Study_ID, ]

cat("Matched individuals:", nrow(merged), "\n")

write.csv(merged, "filtered_phenotypes.csv", row.names = FALSE)
