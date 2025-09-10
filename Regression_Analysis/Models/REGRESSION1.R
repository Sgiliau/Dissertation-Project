library(dplyr)
library(datawizard)
library(sjPlot)

df <- read.csv("final_data_with_depot.csv")
metabolizer_status <- "CYP2D6_CYP2C19_atypical"
covariates <- c("Age_at_Interview", "total_cpz_eq", paste0("PC", 1:5, "_y"), "Sex", "Is_Adherent", "Total_PRS_Z")
outcomes <- c("Number_of_admissions", "ADR_Present", "global_SANS", "global_SAPS", "ZComposite_Imp", "Clozapine_Ever", "APP", "current_depot_use")

df <- df %>%
  datawizard::standardise(select = covariates)

run_model <- function(outcome, df) {
  f <- as.formula(paste(outcome, "~", paste(c(metabolizer_status, covariates), collapse = " + ")))
  vals <- df[[outcome]]
  if (length(unique(na.omit(vals))) == 2) {
    glm(f, data = df, family = binomial)
  } else {
    lm(f, data = df)
  }
}

extract_effect <- function(model) {
  c <- summary(model)$coefficients
  estimate <- c["CYP2D6_CYP2C19_atypical", "Estimate"]
  se <- c["CYP2D6_CYP2C19_atypical", "Std. Error"]
  p <- c["CYP2D6_CYP2C19_atypical", grep("Pr", colnames(c))]

  is_logistic <- inherits(model, "glm") && family(model)$family == "binomial"

  if (is_logistic) {
    OR <- exp(estimate)
    CI_lower <- exp(estimate - 1.96 * se)
    CI_upper <- exp(estimate + 1.96 * se)
  } else {
    OR <- NA
    CI_lower <- estimate - 1.96 * se
    CI_upper <- estimate + 1.96 * se
  }
  return(data.frame(Estimate = estimate, SE = se, OR = OR, CI_lower = CI_lower, CI_upper = CI_upper, p = p))
}

models <- lapply(outcomes, run_model, df = df)
results <- do.call(rbind, lapply(models, extract_effect))
results$outcome <- outcomes
print(results)

write.csv(results, "regression1_plot_data.csv", row.names = FALSE)

tab_model(models,
          file = "REGRESSION1.html") 

