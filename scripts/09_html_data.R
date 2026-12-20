# 09_html_data.R
# Puts the data behind each figure (output/tables/fig_data_*.csv) into the
# interactive report docs/index.html as one inline JSON block, between the
# markers /*DATA-START*/ and /*DATA-END*/. The page's own JavaScript redraws
# the charts from this data. No image files are used.

library(tidyverse)
library(jsonlite)

rd <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
data <- list(
  fees    = rd("fig_data_fig01_spend_by_season_league.csv") |> select(season, league, n, fees_m = total_fees_m),
  source  = rd("fig_data_fig02_value_per_eur_by_source.csv") |>
    mutate(label = str_replace_all(source_label, "\n", " ")) |>
    select(label, n, fees_m = total_fees_m, value_m = total_value_created_m, per_eur = value_per_eur_fee),
  age     = rd("fig_data_fig03_flop_rate_by_age.csv") |> select(band = age_band, n, flops = true_flops, rate = true_flop_rate),
  premium = rd("fig_data_fig04_flop_rate_by_premium_and_fee.csv") |>
    mutate(label = str_replace_all(label, "\n", " ")) |>
    select(q = premium_quintile, label, fee_size, n, flops = true_flops, rate = true_flop_rate),
  clubs   = rd("fig_data_fig05_club_value_vs_squad_mv.csv") |>
    select(club = buying_club, league, signings, fees_m = total_fees_m, value_m = total_value_created_m,
           squad_mv_m = avg_squad_market_value_m, pct = value_created_pct_of_squad_mv, flop_rate = true_flop_rate),
  corr    = rd("fig_data_fig06_correlation_heatmap.csv") |> mutate(across(c(var1, var2), as.character)),
  position = rd("fig_data_fig07_value_created_by_position.csv"),
  model_value = rd("fig_data_fig08_09_model_value.csv") |> select(p = predicted, a = actual),
  model_flop  = rd("fig_data_fig10_model_flop.csv") |> transmute(p = predicted, y = as.integer(actual == "True flop")),
  model_fit   = rd("model_fit_stats.csv") |> select(model, n_used, r_squared, rmse, fitted_below_0_n, fitted_outside_0_1_share),
  model_class = rd("model_classification.csv"),
  real_cases  = rd("model_real_cases.csv") |> select(case, fee_m, fee_premium_m, age_at_transfer, prior12_minutes,
                  pred_value_created_m, pred_flop_probability, cmp_n, cmp_flop_rate, cmp_median_value_created_m, comparison_group)
)
# overall true-flop rate over all has_outcome rows (including the 2 without age)
tr <- read_csv("data/processed/transfers_analysis.csv", show_col_types = FALSE) |> filter(has_outcome)
data$overall <- list(flop_rate = mean(tr$true_flop), n_outcome = nrow(tr), flops = sum(tr$true_flop))

json <- toJSON(data, dataframe = "rows", digits = 4, auto_unbox = TRUE)
html <- read_file("docs/index.html")
html <- str_replace(html, regex("/\\*DATA-START\\*/.*?/\\*DATA-END\\*/", dotall = TRUE),
                    \(m) paste0("/*DATA-START*/", json, "/*DATA-END*/"))  # function: inserts the JSON literally
write_file(html, "docs/index.html")
message("Inserted figure data into docs/index.html (", nchar(json), " characters)")
