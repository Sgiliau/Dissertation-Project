cyp2d6 <- read.delim("CYP2D6.tsv", sep = "\t", stringsAsFactors = FALSE)
cyp2c19 <- read.delim("CYP2C19.tsv", sep = "\t", stringsAsFactors = FALSE)

colnames(cyp2d6)[1] <- "Study_ID"
colnames(cyp2c19)[1] <- "Study_ID"

cyp2d6$Genotype <- gsub(" ", "", cyp2d6$Genotype)
cyp2c19$Genotype <- gsub(" ", "", cyp2c19$Genotype)

cyp2d6_lookup <- c(
  "*1" = 1.0, "*2" = 1.0, "*4" = 0.0, "*10" = 0.25,
  "*17" = 0.5, "*28" = 0, "*35" = 1.0, "*41" = 0.25, "*59" = 0.5, "*117" = 0
)

cyp2c19_lookup <- c(
  "*1" = 1.0, "*2" = 0.0, "*8" = 0.0, "*17" = 1.5
)

calc_AS_from_genotype <- function(geno, lookup) {
  alleles <- unlist(strsplit(geno, "/"))
  if (!all(alleles %in% names(lookup))) {
    warning(paste("Unknown allele(s) in genotype:", geno))
    return(NA)
  }
  sum(lookup[alleles])
}

cyp2d6$CYP2D6_AS <- sapply(cyp2d6$Genotype, calc_AS_from_genotype, lookup = cyp2d6_lookup)

cyp2c19$CYP2C19_AS <- sapply(cyp2c19$Genotype, calc_AS_from_genotype, lookup = cyp2c19_lookup)

as_combined <- merge(
  cyp2d6[, c("Study_ID", "CYP2D6_AS")],
  cyp2c19[, c("Study_ID", "CYP2C19_AS")],
  by = "Study_ID",
  all = TRUE
)

write.csv(as_combined, "Combined_CYP_AS_scores_by_genotype.csv", row.names = FALSE)

