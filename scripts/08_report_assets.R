# 08_report_assets.R
# Prepares the LaTeX report folder for Overleaf: copies the finished figures
# (PDF) into report/static/figures/, writes the model and summary tables as
# LaTeX files into report/static/tables/, and zips report/static for upload.
# The report text itself (report/static/main.tex) is written by hand.

library(tidyverse)

out_dir <- "report/static"
dir.create(file.path(out_dir, "figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "tables"),  recursive = TRUE, showWarnings = FALSE)

# ---- Figures ----------------------------------------------------------------
figs <- list.files("output/figures", pattern = "\\.pdf$", full.names = TRUE)
file.copy(figs, file.path(out_dir, "figures"), overwrite = TRUE)

# ---- Helpers ----------------------------------------------------------------
esc <- function(x) x |> str_replace_all("_", "\\\\_") |> str_replace_all("%", "\\\\%") |>
  str_replace_all("&", "\\\\&") |> str_replace_all("€", "EUR ")
fmt <- function(x, d = 3) formatC(x, format = "f", digits = d, big.mark = ",")
fmt_p <- function(p) ifelse(p < 0.001, "$<$0.001", formatC(p, format = "f", digits = 3))
tex_table <- function(df, align, file) {
  body <- apply(df, 1, \(r) paste0(paste(r, collapse = " & "), " \\\\"))
  lines <- c(paste0("\\begin{tabular}{", align, "}"), "\\toprule",
             paste0(paste(names(df), collapse = " & "), " \\\\"), "\\midrule",
             body, "\\bottomrule", "\\end{tabular}")
  writeLines(lines, file.path(out_dir, "tables", file))
}

# ---- Model coefficient table (both models side by side) -----------------------
term_lab <- c("(Intercept)" = "Intercept", fee_m = "Fee (EUR m)", fee_premium_m = "Fee premium (EUR m)",
              age_at_transfer = "Age at signing (years)", positionDefender = "Defender (vs Attack)",
              positionGoalkeeper = "Goalkeeper (vs Attack)", positionMidfield = "Midfield (vs Attack)",
              buying_leagueES1 = "LaLiga (vs Premier League)", buying_leagueFR1 = "Ligue 1 (vs Premier League)",
              buying_leagueIT1 = "Serie A (vs Premier League)", buying_leagueL1 = "Bundesliga (vs Premier League)",
              sourcesecond_tier_youth = "Youth/reserves/2nd tier (vs tracked league)",
              sourceuntracked = "Untracked league (vs tracked league)",
              prior12_minutes = "Prior-12-month minutes (per 1,000)", prior12_goals = "Prior-12-month goals",
              prior12_assists = "Prior-12-month assists")
mv <- read_csv("output/tables/model_value_created.csv", show_col_types = FALSE)
mf <- read_csv("output/tables/model_true_flop.csv", show_col_types = FALSE)
coef_tab <- mv |> select(term, b1 = estimate, se1 = std_error, p1 = p_value) |>
  left_join(mf |> select(term, b2 = estimate, se2 = std_error, p2 = p_value), by = "term") |>
  # minutes shown per 1,000 so the slopes are readable (display only; p-values unchanged)
  mutate(across(c(b1, se1, b2, se2), \(x) ifelse(term == "prior12_minutes", x * 1000, x))) |>
  transmute(Predictor = term_lab[term],
            `Value created: estimate (SE)` = paste0(fmt(b1), " (", fmt(se1), ")"), `p (value)` = fmt_p(p1),
            `True flop: estimate (SE)` = paste0(fmt(b2, 4), " (", fmt(se2, 4), ")"), `p (flop)` = fmt_p(p2))
tex_table(coef_tab, "lrrrr", "model_coefficients.tex")

fit <- read_csv("output/tables/model_fit_stats.csv", show_col_types = FALSE)
fit_tab <- fit |> transmute(
  Model = c("Value created (OLS, EUR m)", "True flop (linear probability model)"),
  `Rows used` = fmt(n_used, 0), `Left out (blank predictor)` = fmt(rows_left_out_blank_predictor, 0),
  `R$^2$` = fmt(r_squared), `Adj. R$^2$` = fmt(adj_r_squared), RMSE = fmt(rmse, 2),
  `Outcome mean` = fmt(outcome_mean),
  `Fitted outside [0,1]` = ifelse(is.na(fitted_outside_0_1_share), "--",
                                  paste0(fitted_below_0_n + fitted_above_1_n, " (",
                                         fmt(100 * fitted_outside_0_1_share, 1), "\\%)")))
tex_table(fit_tab, "lrrrrrrr", "model_fit.tex")

# ---- Classification table (LPM) --------------------------------------------------
cl <- read_csv("output/tables/model_classification.csv", show_col_types = FALSE)
cl_tab <- cl |> transmute(`Cutoff (predict flop if probability $\\geq$)` = paste0(fmt(cutoff, 3), if_else(str_starts(cutoff_rule, "0.5"), " (course rule)", " (share of flops)")),
  `Flop, predicted flop` = fmt(actual_yes_pred_yes, 0), `Flop, predicted not` = fmt(actual_yes_pred_no, 0),
  `Not flop, predicted flop` = fmt(actual_no_pred_yes, 0), `Not flop, predicted not` = fmt(actual_no_pred_no, 0),
  `Share correct` = paste0(fmt(100 * share_correct, 1), "\\%"),
  `Always guessing not a flop` = paste0(fmt(100 * baseline_always_no, 1), "\\%"))
tex_table(cl_tab, "lrrrrrr", "model_classification.tex")

ex <- read_csv("output/tables/model_example_predictions.csv", show_col_types = FALSE)
ex_tab <- ex |> transmute(`Example signing (bought at market value)` = esc(str_replace(case, "EUR ", "EUR ")),
  `Predicted value created (EUR m)` = fmt(pred_value_created_m, 1),
  `Predicted flop probability` = paste0(fmt(100 * pred_flop_probability, 0), "\\%"))
tex_table(ex_tab, "lrr", "model_examples.tex")

rc <- read_csv("output/tables/model_real_cases.csv", show_col_types = FALSE)
rc_tab <- rc |> transmute(Signing = esc(case), `Fee` = paste0("EUR ", fmt(fee_m, 1), "m"),
  `Premium` = paste0("EUR ", fmt(fee_premium_m, 1), "m"), Age = fmt(age_at_transfer, 1),
  `Predicted value created` = paste0("EUR ", fmt(pred_value_created_m + 1e-9, 1), "m"),  # + tiny so 6.25 rounds to 6.3 like the text
  `Predicted flop probability` = paste0(fmt(100 * pred_flop_probability, 0), "\\%"),
  `Similar past signings: flop rate (n)` = paste0(fmt(100 * cmp_flop_rate, 0), "\\% (", cmp_n, ")"),
  `Similar past: median value created` = paste0("EUR ", fmt(cmp_median_value_created_m, 2), "m"))
tex_table(rc_tab, "lrrrrrrr", "model_real_cases.tex")

# ---- Wrangling summary table -----------------------------------------------------
counts <- read_csv("output/tables/build_counts.csv", show_col_types = FALSE) |>
  transmute(Step = esc(str_trim(step)), Rows = fmt(rows, 0))
tex_table(counts, "lr", "build_counts.tex")

# ---- Outcome by group (has_outcome rows) --------------------------------------------
og <- read_csv("output/tables/explore_outcome_by_group.csv", show_col_types = FALSE) |>
  filter(group %in% c("position", "source", "buying_league"), !is.na(level)) |>
  mutate(level = recode(level, GB1 = "Premier League", ES1 = "LaLiga", IT1 = "Serie A",
                        L1 = "Bundesliga", FR1 = "Ligue 1", top_flight_tracked = "Tracked league",
                        second_tier_youth = "Youth/reserves/2nd tier", untracked = "Untracked league"),
         group = recode(group, position = "Position", source = "Came from", buying_league = "Buying league")) |>
  transmute(Group = group, Level = level, n = fmt(n, 0),
            `Mean value created (EUR m)` = fmt(mean_value_created_m, 2),
            `Value per EUR fee` = fmt(value_per_eur_fee, 2),
            `True flop rate` = paste0(fmt(100 * true_flop_rate, 1), "\\%"))
tex_table(og, "llrrrr", "outcome_by_group.tex")

# ---- Club ranking: top and bottom 10 by total value created -----------------------
rk <- read_csv("output/tables/club_ranking.csv", show_col_types = FALSE) |> filter(ranked)
rk_tab <- bind_rows(slice_max(rk, total_value_created_m, n = 10), slice_min(rk, total_value_created_m, n = 10)) |>
  distinct() |> arrange(desc(total_value_created_m)) |>
  transmute(Club = esc(buying_club), Signings = fmt(signings, 0), `Fees (EUR m)` = fmt(total_fees_m, 0),
            `Value created (EUR m)` = fmt(total_value_created_m, 0),
            `Avg squad market value (EUR m)` = fmt(avg_squad_market_value_m, 0),
            `Value created / squad MV` = ifelse(is.na(value_created_pct_of_squad_mv), "--",
                                                paste0(fmt(value_created_pct_of_squad_mv, 0), "\\%")),
            `True flop rate` = paste0(fmt(100 * true_flop_rate, 0), "\\%"))
tex_table(rk_tab, "lrrrrrr", "club_ranking.tex")

# ---- Zip for Overleaf --------------------------------------------------------------
zip_path <- file.path(out_dir, "overleaf_upload.zip")
if (file.exists(zip_path)) file.remove(zip_path)
old <- setwd(out_dir)
utils::zip("overleaf_upload.zip", c("main.tex", list.files("figures", full.names = TRUE),
                                    list.files("tables", full.names = TRUE)), flags = "-q")
setwd(old)
message("Report assets written to ", out_dir, " and zipped to ", zip_path)

# ---- Slides (presentation/slides.tex, written by hand) ---------------------------
dir.create("presentation/figures", recursive = TRUE, showWarnings = FALSE)
# slides use the title-free versions (the slide heading carries the finding title)
file.copy(list.files("output/figures/slides", pattern = "\\.pdf$", full.names = TRUE), "presentation/figures", overwrite = TRUE)
slides_zip <- "presentation/overleaf_slides_upload.zip"
if (file.exists(slides_zip)) file.remove(slides_zip)
old <- setwd("presentation")
utils::zip("overleaf_slides_upload.zip", c("slides.tex", list.files("figures", full.names = TRUE)), flags = "-q")
setwd(old)
message("Slide assets written to presentation/ and zipped to ", slides_zip)
