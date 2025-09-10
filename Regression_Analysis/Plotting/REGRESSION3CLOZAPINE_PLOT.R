library(dplyr)
library(broom)
library(ggplot2)
library(datawizard)

df <- read.csv("final_data_with_depot.csv")
df_sub <- df %>% filter(Clozapine_Ever == 1)

activity_scores <- c("CYP1A2_AS", "CYP2D6_AS", "CYP2C19_AS")
covariates_to_standardise <- c("Age_at_Interview", "total_cpz_eq", "Total_PRS_Z")

base_covariates <- c(covariates_to_standardise, "Sex", "Total_PRS_Z",
                     "PC1_y", "PC2_y", "PC3_y", "PC4_y", "PC5_y")
adherence_covariate <- "Is_Adherent"

df_sub <- df_sub %>%
  datawizard::standardise(select = all_of(covariates_to_standardise))

outcomes <- c("Number_of_admissions", "ADR_Present", "global_SANS", "global_SAPS",
              "ZComposite_Imp", "APP", "current_depot_use")

run_model <- function(outcome, data_frame) {
  # Define the predictors for THIS specific model
  current_predictors <- c(activity_scores, base_covariates)
  
    if (!outcome %in% c("APP", "current_depot_use")) {
    current_predictors <- c(current_predictors, adherence_covariate)
  }
  
  f <- as.formula(paste(outcome, "~", paste(current_predictors, collapse = " + ")))
  vals <- data_frame[[outcome]]
  if (length(unique(na.omit(vals))) == 2) {
    glm(f, data = data_frame, family = binomial)
  } else {
    lm(f, data = data_frame)
  }
}

tidy_model_robust <- function(model, outcome_name, model_type) {
  tidy_output <- tryCatch({
    broom::tidy(model, conf.int = TRUE)
  }, error = function(e) {
    warning(paste("Could not compute CIs for outcome:", outcome_name, "- likely due to rank-deficiency. Error:", e$message))
    broom::tidy(model, conf.int = FALSE)
  })

  if (!"conf.low" %in% names(tidy_output)) tidy_output$conf.low <- NA
  if (!"conf.high" %in% names(tidy_output)) tidy_output$conf.high <- NA
  tidy_output$outcome <- outcome_name
  return(tidy_output)
}

models <- lapply(outcomes, run_model, data_frame = df_sub)
model_types <- sapply(models, function(m) if(inherits(m, "glm")) "logistic" else "linear")

all_results <- mapply(tidy_model_robust, models, outcomes, model_types, SIMPLIFY = FALSE)
all_results <- bind_rows(all_results)

plot_data_filtered <- all_results %>% filter(term != "(Intercept)")

predictor_labels <- c(
  "CYP1A2_AS"             = "CYP1A2 AS",
  "CYP2D6_AS"             = "CYP2D6 AS",
  "CYP2C19_AS"            = "CYP2C19 AS",
  "total_cpz_eq"            = "CPZ Dose",
  "Is_Adherent"             = "Adherence",
  "Total_PRS_Z"             = "Schizophrenia PRS",
  "Age_at_Interview"        = "Age",
  "Sex"                     = "Sex (Female vs. Male)"
)

predictor_order <- c(
  "CYP1A2 AS", "CYP2D6 AS", "CYP2C19 AS", "CPZ Dose",
  "Adherence", "Schizophrenia PRS", "Age", "Sex (Female vs. Male)"
)

plot_data_filtered <- plot_data_filtered %>%
  filter(term %in% names(predictor_labels))

plot_data_prepared <- plot_data_filtered %>%
  mutate(
    Predictor = recode(term, !!!predictor_labels),
    Predictor = factor(Predictor, levels = rev(predictor_order)),
    Significance = ifelse(p.value < 0.05, "p < 0.05", "p >= 0.05")
  )

binary_outcomes <- c("ADR_Present", "APP", "current_depot_use")
continuous_outcomes <- c("Number_of_admissions", "global_SANS", "global_SAPS", "ZComposite_Imp")

plot_data_binary <- plot_data_prepared %>% filter(outcome %in% binary_outcomes)
plot_data_continuous <- plot_data_prepared %>% filter(outcome %in% continuous_outcomes)

plot_data_binary$outcome_label <- factor(plot_data_binary$outcome,
                                           levels = binary_outcomes,
                                           labels = c("ADR Present", "APP", "Current Depot Use"))

plot_data_continuous$outcome_label <- factor(plot_data_continuous$outcome,
                                               levels = continuous_outcomes,
                                               labels = c("Number of Admissions", "Global SANS", "Global SAPS", "Z-Composite Impairment"))

plot_binary <- ggplot(plot_data_binary, aes(y = Predictor, x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  geom_point(aes(color = Significance), size = 2.5) +
  geom_errorbarh(aes(color = Significance), height = 0.2) +
  scale_color_manual(values = c("p < 0.05" = "blue", "p >= 0.05" = "black")) +
  labs(
    title = "Effects of Activity Score on Clozapine Patients with Binary Outcomes",
    x = "Log(Odds Ratio) and 95% Confidence Interval",
    y = NULL,
    color = "Significance"
  ) +
  facet_wrap(~outcome_label, ncol = 3) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave("REGRESSION_CLOZAPINE_binary.pdf", plot = plot_binary, width = 12, height = 7)

plot_continuous <- ggplot(plot_data_continuous, aes(y = Predictor, x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  geom_point(aes(color = Significance), size = 2.5) +
  geom_errorbarh(aes(color = Significance), height = 0.2) +
  scale_color_manual(values = c("p < 0.05" = "blue", "p >= 0.05" = "black")) +
  labs(
    title = "Effects of Activity Score on Clozapine Patients with Continuous Outcomes",
    x = "Beta Estimate (B) and 95% Confidence Interval",
    y = NULL,
    color = "Significance"
  ) +
  facet_wrap(~outcome_label, ncol = 2) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave("REGRESSION_CLOZAPINE_continuous.pdf", plot = plot_continuous, width = 10, height = 8)
