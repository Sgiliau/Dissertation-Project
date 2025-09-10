library(dplyr)
library(datawizard)
library(sjPlot)

df <- read.csv("final_data_with_depot.csv")

covariates <- c("Age_at_Interview", "total_cpz_eq", paste0("PC", 1:5, "_y"), "Sex", "Is_Adherent", "Total_PRS_Z")
outcomes <- c("Number_of_admissions", "ADR_Present", "global_SANS", "global_SAPS", "ZComposite_Imp", "Clozapine_Ever", "APP", "current_depot_use")

df <- df %>% datawizard::standardise(select = covariates)

mod_strong_inhibitors <- c("CYP2D6_in_mod_strong", "CYP2C19_in_mod_strong")

run_model_mod_strong <- function(outcome, df) {
  predictors <- c(
    "CYP2D6_AS*CYP2D6_in_mod_strong",
    "CYP2C19_AS*CYP2C19_in_mod_strong",
    covariates
  )
  f <- as.formula(paste(outcome, "~", paste(predictors, collapse = " + ")))
  
  vals <- df[[outcome]]
  if(length(unique(na.omit(vals))) == 2){
    glm(f, data = df, family = binomial)
  } else {
    lm(f, data = df)
  }
}

terms_to_extract <- c(
  "CYP2D6_AS", "CYP2D6_in_mod_strong", "CYP2D6_AS:CYP2D6_in_mod_strong",
  "CYP2C19_AS", "CYP2C19_in_mod_strong", "CYP2C19_AS:CYP2C19_in_mod_strong"
)

extract_effect <- function(model) {
  c <- summary(model)$coefficients
  is_logistic <- inherits(model, "glm") && family(model)$family == "binomial"
  
  res <- lapply(terms_to_extract, function(pred) {
    if(!(pred %in% rownames(c))) {
      return(data.frame(Predictor = pred, Estimate = NA, SE = NA, OR = NA, CI_lower = NA, CI_upper = NA, p = NA))
    }
    estimate <- c[pred, "Estimate"]
    se <- c[pred, "Std. Error"]
    p_val <- c[pred, grep("Pr", colnames(c))]
    
    if(is_logistic) {
      OR <- exp(estimate)
      CI_lower <- exp(estimate - 1.96 * se)
      CI_upper <- exp(estimate + 1.96 * se)
    } else {
      OR <- NA
      CI_lower <- estimate - 1.96 * se
      CI_upper <- estimate + 1.96 * se
    }
    data.frame(Predictor = pred, Estimate = estimate, SE = se, OR = OR, CI_lower = CI_lower, CI_upper = CI_upper, p = p_val)
  })
  do.call(rbind, res)
}

models <- lapply(outcomes, run_model_mod_strong, df = df)
results_list <- lapply(models, extract_effect)
results <- do.call(rbind, results_list)
results$outcome <- rep(outcomes, each = length(terms_to_extract))

print(results)

tab_model(models, file = "mod_strong_inhibitors.html")

