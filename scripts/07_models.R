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
  rmse = c(sqrt(mean(residuals(m_value)^2)), sqrt(mean(residuals(m_flop)^2))),
  fitted_min = c(min(fitted(m_value)), min(fitted(m_flop))),
  fitted_max = c(max(fitted(m_value)), max(fitted(m_flop))),
  outcome_mean = c(mean(model.frame(m_value)$value_created_m), mean(model.frame(m_flop)$true_flop)),
  fitted_below_0_n   = c(NA, sum(fitted_flop < 0)),
  fitted_above_1_n   = c(NA, sum(fitted_flop > 1)),
  fitted_outside_0_1_share = c(NA, mean(fitted_flop < 0 | fitted_flop > 1))
) |> mutate(across(where(is.double), \(x) signif(x, 4)))
write_csv(fit_stats, "output/tables/model_fit_stats.csv")

# ---- Fitted equations ----------------------------------------------------------
equation <- function(m, y) {
  b <- coef(m)
  terms <- paste0(ifelse(b[-1] < 0, " - ", " + "), signif(abs(b[-1]), 3), " x ", names(b)[-1], collapse = "")
  paste0(y, " = ", signif(b[1], 4), terms)
}
writeLines(c(equation(m_value, "value_created_m"), "", equation(m_flop, "P(true_flop)")),
           "output/tables/model_equations.txt")

# ---- Classification tables for the LPM -----------------------------------------
mf_data <- model.frame(m_flop)
actual <- mf_data$true_flop
class_table <- function(cutoff, label) {
  pred <- as.integer(fitted_flop >= cutoff)
  tibble(cutoff_rule = label, cutoff = cutoff,
         actual_yes_pred_yes = sum(actual == 1 & pred == 1), actual_yes_pred_no = sum(actual == 1 & pred == 0),
         actual_no_pred_yes  = sum(actual == 0 & pred == 1), actual_no_pred_no  = sum(actual == 0 & pred == 0),
         share_predicted_yes = mean(pred), share_correct = mean(pred == actual),
         baseline_always_no  = mean(actual == 0))
}
classification <- bind_rows(class_table(0.5, "0.5 (course rule)"),
                            class_table(mean(actual), "base rate (share of flops)")) |>
  mutate(across(where(is.double) & !matches("cutoff"), \(x) round(x, 4)), cutoff = round(cutoff, 4))
write_csv(classification, "output/tables/model_classification.csv")

# ---- Predictions for example signings the director cares about -----------------
# Example signings bought at market value (premium = 0), from a tracked league, with median prior-12-month stats of tracked-league signings
typ <- o |> filter(source == "top_flight_tracked")
examples <- tibble(
  case = c("20-year-old attacker, EUR 10m, Premier League", "26-year-old defender, EUR 10m, Premier League",
           "20-year-old attacker, EUR 10m, Bundesliga", "29-year-old attacker, EUR 40m, Premier League"),
  fee_m = c(10, 10, 10, 40), age_at_transfer = c(20, 26, 20, 29),
  position = c("Attack", "Defender", "Attack", "Attack"), buying_league = c("GB1", "GB1", "L1", "GB1"),
  source = "top_flight_tracked", fee_premium_m = 0,
  prior12_minutes = median(typ$prior12_minutes), prior12_goals = median(typ$prior12_goals),
  prior12_assists = median(typ$prior12_assists)) |>
  mutate(position = factor(position, levels = levels(o$position)),
         buying_league = factor(buying_league, levels = levels(o$buying_league)),
         source = factor(source, levels = levels(o$source)))
examples <- examples |>
  mutate(pred_value_created_m = round(predict(m_value, examples), 2),
         pred_flop_probability = round(predict(m_flop, examples), 3))
write_csv(examples, "output/tables/model_example_predictions.csv")

# ---- Two real recent signings, chosen by Carlo (outside the data: moves after July 2026) ----
# Otávio (player_id 1094885): fee from Carlo; birth date, market value (last valuation 2026-05-28)
#   and prior-12-month stats (to the end of the data) from the raw tables; signing date assumed 2026-07-01.
# Djylian N'Guessan (player_id 1200419): fee, market value and age supplied by Carlo;
#   0 tracked minutes in the prior 12 months (Ligue 2 is not tracked), selling club in the clubs table.
real_cases <- tibble(
  case = c("Otávio, CB, Estrela Amadora to Eintracht Frankfurt", "Djylian N'Guessan, CF, Saint-Étienne to Liverpool"),
  fee_m = c(4.5, 5), mv_at_transfer_m = c(1.5, 4), age_at_transfer = c(20.6, 18),
  position = c("Defender", "Attack"), buying_league = c("L1", "GB1"),
  source = c("top_flight_tracked", "second_tier_youth"),
  prior12_minutes = c(1356, 0), prior12_goals = c(0, 0), prior12_assists = c(1, 0),
  inputs_from = c("fee: Carlo; other inputs: raw data (signing date assumed 1 Jul 2026)",
                  "fee, market value, age: Carlo; prior minutes and source: raw data")) |>
  mutate(fee_premium_m = fee_m - mv_at_transfer_m,
         position = factor(position, levels = levels(o$position)),
         buying_league = factor(buying_league, levels = levels(o$buying_league)),
         source = factor(source, levels = levels(o$source)))
real_cases <- real_cases |>
  mutate(pred_value_created_m = round(predict(m_value, real_cases), 2),
         pred_flop_probability = round(predict(m_flop, real_cases), 3))
# historical comparison groups for each case
cmp <- function(f) { g <- filter(o, !!f); tibble(cmp_n = nrow(g), cmp_flop_rate = round(mean(g$true_flop), 3),
                                                cmp_median_value_created_m = median(g$value_created_m)) }
real_cases <- bind_cols(real_cases, bind_rows(
  cmp(quo(buying_league == "L1" & fee_m < 5 & age_at_transfer < 21)),
  cmp(quo(buying_league == "GB1" & fee_m >= 2.5 & fee_m <= 7.5 & age_at_transfer < 20))),
  comparison_group = c("Bundesliga signings under EUR 5m, aged under 21",
                       "Premier League signings EUR 2.5-7.5m, aged under 20"))
write_csv(real_cases, "output/tables/model_real_cases.csv")

# ---- Model figures ---------------------------------------------------------------
theme_set(theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold", size = 13),
          plot.title.position = "plot", panel.grid.minor = element_blank(),
          plot.caption = element_text(colour = "#666666", hjust = 0)))
pdf_euro <- function(filename, ...) grDevices::pdf(filename, ..., encoding = "ISOLatin9.enc")
save_model_fig <- function(p, name, w = 7.5, h = 4.5) {
  ggsave(file.path("output/figures", paste0(name, ".png")), p, width = w, height = h, dpi = 300, bg = "white")
  ggsave(file.path("output/figures", paste0(name, ".pdf")), p, width = w, height = h, device = pdf_euro)
  dir.create("output/figures/slides", showWarnings = FALSE)
  ggsave(file.path("output/figures/slides", paste0(name, ".pdf")), p + labs(title = NULL),
         width = w, height = h * 0.92, device = pdf_euro)
}
mv_df <- tibble(actual = model.frame(m_value)$value_created_m, predicted = fitted(m_value), error = residuals(m_value))
p_a <- ggplot(mv_df, aes(predicted, actual)) +
  geom_point(alpha = 0.25, colour = "#257de0", size = 1.2) +
  geom_abline(slope = 1, intercept = 0, colour = "#ec4647", linewidth = 0.8) +
  scale_x_continuous(labels = scales::label_number(prefix = "€", suffix = "m")) +
  scale_y_continuous(labels = scales::label_number(prefix = "€", suffix = "m")) +
  labs(title = "Value-created model: predicted vs actual", x = "Predicted value created", y = "Actual value created",
       caption = paste0("OLS on ", scales::comma(nobs(m_value)), " signings. Red line = perfect prediction. R² = ",
                        round(summary(m_value)$r.squared, 3), ", RMSE = €", round(fit_stats$rmse[1], 1), "m."))
save_model_fig(p_a, "fig08_model_value_pred_vs_actual")
write_csv(mv_df |> mutate(across(everything(), \(x) round(x, 2))), "output/tables/fig_data_fig08_09_model_value.csv")
p_b <- ggplot(mv_df, aes(predicted, error)) +
  geom_hline(yintercept = 0, colour = "#999999") +
  geom_point(alpha = 0.25, colour = "#257de0", size = 1.2) +
  scale_x_continuous(labels = scales::label_number(prefix = "€", suffix = "m")) +
  scale_y_continuous(labels = scales::label_number(prefix = "€", suffix = "m")) +
  labs(title = "Value-created model: prediction errors vs predicted values", x = "Predicted value created",
       y = "Error (actual - predicted)", caption = paste0("OLS on ", scales::comma(nobs(m_value)), " signings."))
save_model_fig(p_b, "fig09_model_value_errors")
lp_df <- tibble(actual = factor(ifelse(actual == 1, "True flop", "Not a flop"), levels = c("Not a flop", "True flop")),
                predicted = fitted_flop)
p_c <- ggplot(lp_df, aes(predicted, fill = actual)) +
  geom_histogram(binwidth = 0.02, boundary = 0, position = "identity", alpha = 0.6, colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = "#666666") +
  scale_fill_manual(values = c("Not a flop" = "#257de0", "True flop" = "#f47230"), name = NULL) +
  scale_x_continuous(labels = scales::label_percent()) +
  labs(title = "Flop model: predicted flop probability for actual flops and non-flops",
       x = "Predicted probability of a true flop", y = "Signings",
       caption = paste0("Linear probability model on ", scales::comma(nobs(m_flop)), " signings. Dashed line = 0.5 cutoff. ",
                        sum(fitted_flop < 0), " predictions fall below 0.")) +
  theme(legend.position = "top")
save_model_fig(p_c, "fig10_model_flop_predicted_prob")
write_csv(lp_df |> mutate(predicted = round(predicted, 3)), "output/tables/fig_data_fig10_model_flop.csv")

print(fit_stats, width = Inf)
print(classification, width = Inf)
print(examples |> select(case, pred_value_created_m, pred_flop_probability))
print(real_cases |> select(case, pred_value_created_m, pred_flop_probability, cmp_n, cmp_flop_rate, cmp_median_value_created_m), width = Inf)
print(coef_table(m_value)); print(coef_table(m_flop))
