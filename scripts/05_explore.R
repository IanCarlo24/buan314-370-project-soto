# 05_explore.R
# Summary tables and correlation matrix. Every table carries n (the count behind
# each average or percentage). Writes output/tables/explore_*.csv.

library(tidyverse)

tr <- read_csv("data/processed/transfers_analysis.csv", show_col_types = FALSE) |>
  mutate(
    age_band = cut(age_at_transfer, c(-Inf, 21, 24, 27, 30, Inf), right = TRUE,
                   labels = c("21 and under", "22-24", "25-27", "28-30", "31+")),
    fee_band = cut(fee_m, c(0, 1, 5, 15, 30, 60, Inf),
                   labels = c("under 1m", "1-5m", "5-15m", "15-30m", "30-60m", "60m+"))
  )
o <- filter(tr, has_outcome)
o <- o |> mutate(premium_quintile = ntile(fee_premium_m, 5))  # 1 = paid least above market value

# ---- 1. Numeric summary ----------------------------------------------------------
num_vars <- c("fee_m", "mv_at_transfer_m", "fee_premium_m", "age_at_transfer",
              "prior12_minutes", "prior12_goals", "prior12_assists",
              "mv_2y_m", "value_created_m", "post2y_minutes", "key_contrib")
summ <- function(d, label) {
  d |> select(all_of(num_vars)) |>
    pivot_longer(everything(), names_to = "variable") |>
    group_by(variable) |>
    summarise(n = sum(!is.na(value)), missing = sum(is.na(value)),
              mean = mean(value, na.rm = TRUE), sd = sd(value, na.rm = TRUE),
              min = min(value, na.rm = TRUE), p25 = quantile(value, .25, na.rm = TRUE),
              median = median(value, na.rm = TRUE), p75 = quantile(value, .75, na.rm = TRUE),
              max = max(value, na.rm = TRUE), .groups = "drop") |>
    mutate(rows = label, across(where(is.double), \(x) round(x, 2)))
}
write_csv(summ(o, "has_outcome"), "output/tables/explore_numeric_summary.csv")

# ---- 2. Outcome by group -----------------------------------------------------------
by_group <- function(var) {
  o |> group_by(level = as.character(.data[[var]])) |>
    summarise(n = n(),
              mean_value_created_m   = mean(value_created_m),
              median_value_created_m = median(value_created_m),
              value_per_eur_fee      = sum(value_created_eur) / sum(fee_eur),
              lost_value_n = sum(lost_value), lost_value_rate = mean(lost_value),
              true_flop_n  = sum(true_flop),  true_flop_rate  = mean(true_flop),
              .groups = "drop") |>
    mutate(group = var, .before = 1)
}
groups <- c("position", "age_band", "source", "buying_league", "fee_band", "premium_quintile")
outcome_by_group <- map_dfr(groups, by_group) |> mutate(across(where(is.double), \(x) round(x, 3)))
write_csv(outcome_by_group, "output/tables/explore_outcome_by_group.csv")

# ---- 3. Spending per season and league (all rows, outcome or not) --------------------
spend <- tr |> group_by(season_start, buying_league) |>
  summarise(n = n(), total_fees_m = sum(fee_m), median_fee_m = median(fee_m), .groups = "drop")
write_csv(spend, "output/tables/explore_spend_by_season_league.csv")

# ---- 4. Categorical counts ---------------------------------------------------------
cats <- map_dfr(c("position", "source", "buying_league", "age_band"),
                \(v) tr |> count(level = as.character(.data[[v]])) |>
                  mutate(variable = v, share = round(n / sum(n), 3), .before = 1))
write_csv(cats, "output/tables/explore_category_counts.csv")

# ---- 5. Correlation matrix (has_outcome rows, pairwise complete) ----------------------
cor_vars <- c("value_created_m", "true_flop", "fee_m", "mv_at_transfer_m", "fee_premium_m",
              "age_at_transfer", "prior12_minutes", "prior12_goals", "prior12_assists")
cm <- cor(select(o, all_of(cor_vars)), use = "pairwise.complete.obs")
cor_long <- as_tibble(cm, rownames = "var1") |>
  pivot_longer(-var1, names_to = "var2", values_to = "r") |> mutate(r = round(r, 3))
write_csv(as_tibble(round(cm, 3), rownames = "variable"), "output/tables/explore_correlation_matrix.csv")
write_csv(cor_long, "output/tables/explore_correlation_long.csv")

message("has_outcome rows: ", nrow(o), "; all scope rows: ", nrow(tr))
print(outcome_by_group |> select(group, level, n, mean_value_created_m, true_flop_rate), n = 40)
print(round(cm[, 1:2], 2))
