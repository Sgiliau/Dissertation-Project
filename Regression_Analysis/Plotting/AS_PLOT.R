library(dplyr)
library(broom)
library(ggplot2)
library(datawizard)

df <- read.csv("final_data_with_depot.csv")

continuous_covariates <- c("Age_at_Interview", "total_cpz_eq", "Total_PRS_Z")
df <- df %>%
  datawizard::standardise(select = all_of(continuous_covariates))

activity_scores <- c("CYP2D6_AS", "CYP2C19_AS")
covariates <- c("Age_at_Interview", "total_cpz_eq", "Sex", "Is_Adherent", "Total_PRS_Z",
                "PC1_y", "PC2_y", "PC3_y", "PC4_y", "PC5_y")
all_predictors_for_model <- c(activity_scores, covariates)

outcomes <- c("Number_of_admissions", "ADR_Present", "global_SANS", "global_SAPS",
              "ZComposite_Imp", "Clozapine_Ever", "APP", "current_depot_use")

all_results <- lapply(outcomes, function(outcome) {
  formula_str <- paste(outcome, "~", paste(all_predictors_for_model, collapse = " + "))
  f <- as.formula(formula_str)
  
  is_binary <- length(unique(na.omit(df[[outcome]]))) == 2
  model <- if (is_binary) glm(f, data = df, family = binomial) else lm(f, data = df)
  
  tidy_model <- broom::tidy(model, conf.int = TRUE)
  
  if (is_binary) {
    tidy_model <- tidy_model %>%
      mutate(OR = exp(estimate), conf.low = exp(conf.low), conf.high = exp(conf.high)) %>%
      select(term, estimate = OR, conf.low, conf.high, p.value)
  }
  
  tidy_model$outcome <- outcome
  return(tidy_model)
})
all_results_df <- bind_rows(all_results)

predictors_to_plot <- c(
  "CYP2D6_AS"                 = "CYP2D6 AS",
  "CYP2C19_AS"                = "CYP2C19 AS",
  "total_cpz_eq"              = "CPZ Dose",
  "Is_Adherent"               = "Adherence",
  "Total_PRS_Z"               = "Schizophrenia PRS",
  "Age_at_Interview"          = "Age",
  "Sex"                       = "Sex (Female vs. Male)"
)

predictor_order <- c(
  "CYP2D6 AS",
  "CYP2C19 AS",
  "CPZ Dose",
  "Adherence",
  "Schizophrenia PRS",
  "Age",
  "Sex (Female vs. Male)"
)

plot_data_prepared <- all_results_df %>%
  filter(term %in% names(predictors_to_plot)) %>%
  mutate(
    Predictor = recode(term, !!!predictors_to_plot),
    Predictor = factor(Predictor, levels = rev(predictor_order)),
    Significance = ifelse(p.value < 0.05, "p < 0.05", "p >= 0.05")
  )

binary_outcomes <- c("ADR_Present", "Clozapine_Ever", "APP", "current_depot_use")
continuous_outcomes <- c("Number_of_admissions", "global_SANS", "global_SAPS", "ZComposite_Imp")

plot_data_binary <- plot_data_prepared %>% filter(outcome %in% binary_outcomes)
plot_data_continuous <- plot_data_prepared %>% filter(outcome %in% continuous_outcomes)

plot_data_binary$outcome_label <- factor(plot_data_binary$outcome,
                                           levels = binary_outcomes,
                                           labels = c("ADR Present", "Clozapine Ever", "APP", "Current Depot Use"))

plot_data_continuous$outcome_label <- factor(plot_data_continuous$outcome,
                                               levels = continuous_outcomes,
                                               labels = c("Number of Admissions", "Global SANS", "Global SAPS", "Z-Composite Impairment"))

plot_binary <- ggplot(plot_data_binary, aes(y = Predictor, x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_vline(xintercept = 1, linetype = "dashed", color = "grey70") +
  geom_point(aes(color = Significance), size = 2.5) +
  geom_errorbarh(aes(color = Significance), height = 0.2) +
  scale_color_manual(values = c("p < 0.05" = "blue", "p >= 0.05" = "black")) +
  scale_x_log10() +
  labs(
    title = "Activity Score Analysis with Binary Variables",
    x = "Odds Ratio (OR) and 95% Confidence Interval",
    y = NULL
  ) +
  facet_wrap(~outcome_label, ncol = 2) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        plot.title = element_text(hjust = 0.5, face = "bold"))

plot_continuous <- ggplot(plot_data_continuous, aes(y = Predictor, x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  geom_point(aes(color = Significance), size = 2.5) +
  geom_errorbarh(aes(color = Significance), height = 0.2) +
  scale_color_manual(values = c("p < 0.05" = "blue", "p >= 0.05" = "black")) +
  labs(
    title = "Activity Score Analysis with Continuous Variables",
    x = "Beta Estimate (B) and 95% Confidence Interval",
    y = NULL
  ) +
  facet_wrap(~outcome_label, ncol = 2) + # ** REMOVED scales = "free_x" **
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave("Analysis2_AS_Binary_Outcomes.pdf", plot = plot_binary, width = 10, height = 8)

ggsave("Analysis2_AS_Continuous_Outcomes.pdf", plot = plot_continuous, width = 10, height = 8)
