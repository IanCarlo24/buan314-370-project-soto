# 07_models.R
# Two ordinary least squares (OLS) models on all rows with a 2-year outcome:
#   1. value_created_m (EUR millions)   - linear regression
#   2. true_flop (1/0)                  - linear probability model (LPM)
# Same predictors in both, all known at signing. No data split, no automatic
# variable selection. Rows with a blank predictor are left out by lm(); the
# number used is reported.
# Writes output/tables/model_value_created.csv, model_true_flop.csv, model_fit_stats.csv.

library(tidyverse)

o <- read_csv("data/processed/transfers_analysis.csv", show_col_types = FALSE) |>
  filter(has_outcome) |>
  mutate(position      = relevel(factor(position), ref = "Attack"),
         buying_league = relevel(factor(buying_league), ref = "GB1"),
         source        = relevel(factor(source), ref = "top_flight_tracked"))

rhs <- "fee_m + fee_premium_m + age_at_transfer + position + buying_league + source +
        prior12_minutes + prior12_goals + prior12_assists"

m_value <- lm(as.formula(paste("value_created_m ~", rhs)), data = o)
m_flop  <- lm(as.formula(paste("true_flop ~", rhs)), data = o)

coef_table <- function(m) {
  s <- summary(m)$coefficients
  tibble(term = rownames(s), estimate = s[, 1], std_error = s[, 2],
         t_value = s[, 3], p_value = s[, 4]) |>
    mutate(across(where(is.double), \(x) signif(x, 4)))
}
write_csv(coef_table(m_value), "output/tables/model_value_created.csv")
write_csv(coef_table(m_flop),  "output/tables/model_true_flop.csv")

fitted_flop <- fitted(m_flop)
fit_stats <- tibble(
  model = c("value_created_m (OLS)", "true_flop (LPM)"),
  rows_with_outcome = nrow(o),
  n_used = c(nobs(m_value), nobs(m_flop)),
  rows_left_out_blank_predictor = nrow(o) - n_used,
  r_squared = c(summary(m_value)$r.squared, summary(m_flop)$r.squared),
  adj_r_squared = c(summary(m_value)$adj.r.squared, summary(m_flop)$adj.r.squared),
  residual_se = c(sigma(m_value), sigma(m_flop)),
  outcome_mean = c(mean(model.frame(m_value)$value_created_m), mean(model.frame(m_flop)$true_flop)),
  fitted_below_0_n   = c(NA, sum(fitted_flop < 0)),
  fitted_above_1_n   = c(NA, sum(fitted_flop > 1)),
  fitted_outside_0_1_share = c(NA, mean(fitted_flop < 0 | fitted_flop > 1))
) |> mutate(across(where(is.double), \(x) signif(x, 4)))
write_csv(fit_stats, "output/tables/model_fit_stats.csv")

print(fit_stats, width = Inf)
print(coef_table(m_value)); print(coef_table(m_flop))
