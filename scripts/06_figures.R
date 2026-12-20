# 06_figures.R
# Static figures for the report and slides. Each figure is saved as PNG and PDF
# in output/figures/, and the exact numbers behind it as output/tables/fig_data_*.csv
# (the HTML report rebuilds the same charts from these CSVs).
# Titles are neutral descriptions until Carlo approves finding-style wording.

library(tidyverse)

tr <- read_csv("data/processed/transfers_analysis.csv", show_col_types = FALSE)
o  <- filter(tr, has_outcome)
ranking <- read_csv("output/tables/club_ranking.csv", show_col_types = FALSE)
cm <- read_csv("output/tables/explore_correlation_long.csv", show_col_types = FALSE)

# ---- Palette and theme (validated default palette, light mode) ----
blue <- "#257de0"; red <- "#ec4647"; grey_mid <- "#efefef"
league_cols <- c("Premier League" = "#257de0", "LaLiga" = "#f47230", "Serie A" = "#00b894",
                 "Bundesliga" = "#f2a600", "Ligue 1" = "#ee7fac")
league_name <- c(GB1 = "Premier League", ES1 = "LaLiga", IT1 = "Serie A", L1 = "Bundesliga", FR1 = "Ligue 1")
n_note <- function(n) paste0("n = ", scales::comma(n))
theme_set(theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        plot.title = element_text(face = "bold", size = 13), plot.title.position = "plot",
        plot.caption = element_text(colour = "#666666", hjust = 0),
        axis.text = element_text(colour = "#444444"), legend.position = "top"))
src_caption <- "Source: transfermarkt-datasets (Transfermarkt), paid transfers into top-5 league clubs."

# PDF device with an encoding that includes the euro sign (no extra software needed)
pdf_euro <- function(filename, ...) grDevices::pdf(filename, ..., encoding = "ISOLatin9.enc")
save_fig <- function(p, name, data, w = 7.5, h = 4.5) {
  p <- p + labs(caption = str_wrap(p$labels$caption, 105))
  ggsave(file.path("output/figures", paste0(name, ".png")), p, width = w, height = h, dpi = 300, bg = "white")
  ggsave(file.path("output/figures", paste0(name, ".pdf")), p, width = w, height = h, device = pdf_euro)
  write_csv(data, file.path("output/tables", paste0("fig_data_", name, ".csv")))
}
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

# ---- Fig 1: total fees per season by league (all scope rows) ----
d1 <- tr |> group_by(season_start, buying_league) |>
  summarise(n = n(), total_fees_m = sum(fee_m), .groups = "drop") |>
  mutate(league = factor(league_name[buying_league], levels = names(league_cols)),
         season = paste0(season_start, "/", str_sub(season_start + 1, 3, 4)))
p1 <- ggplot(d1, aes(season, total_fees_m, fill = league)) +
  geom_col(width = 0.75, colour = "white", linewidth = 0.3) +
  scale_fill_manual(values = league_cols, name = NULL) +
  scale_y_continuous(labels = scales::label_number(prefix = "€", suffix = "m", big.mark = ","),
                     expand = expansion(mult = c(0, 0.05))) +
  labs(title = "Total transfer fees paid per season, by league", x = NULL, y = "Total fees",
       caption = paste0(src_caption, " ", n_note(sum(d1$n)), " transfers. 2026/27 = window open at data end.")) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
save_fig(p1, "fig01_spend_by_season_league", d1)

# ---- Fig 2: value created per euro of fee, by player source ----
src_lab <- c(top_flight_tracked = "Tracked league\n(played in prior 12 months)",
             second_tier_youth = "Tracked club, no matches\n(youth / reserves / 2nd tier)",
             untracked = "Untracked league")
d2 <- o |> group_by(source) |>
  summarise(n = n(), total_fees_m = sum(fee_m), total_value_created_m = sum(value_created_m),
            value_per_eur_fee = sum(value_created_eur) / sum(fee_eur), .groups = "drop") |>
  mutate(source_label = src_lab[source])
p2 <- ggplot(d2, aes(reorder(source_label, value_per_eur_fee), value_per_eur_fee)) +
  geom_col(fill = blue, width = 0.6) +
  geom_hline(yintercept = 0, colour = "#999999") +
  geom_text(aes(label = paste0(sprintf("%+.2f", value_per_eur_fee), "  (", n_note(n), ")"),
                hjust = ifelse(value_per_eur_fee >= 0, -0.1, 1.1)), size = 3.4) +
  coord_flip(clip = "off") +
  scale_y_continuous(expand = expansion(mult = 0.35)) +
  labs(title = "Value created per €1 of fee, by where the player came from",
       x = NULL, y = "Value created per € of fee (sum of value created / sum of fees)",
       caption = paste0(src_caption, " Signings 2013/14-2023/24 with a 2-year outcome.")) +
  theme(panel.grid.major.y = element_blank(), panel.grid.major.x = element_line())
save_fig(p2, "fig02_value_per_eur_by_source", d2)

# ---- Fig 3: true flop rate by age band ----
age_bands <- function(x) cut(x, c(-Inf, 21, 24, 27, 30, Inf),
                             labels = c("21 and under", "22-24", "25-27", "28-30", "31+"))
d3 <- o |> filter(!is.na(age_at_transfer)) |> mutate(age_band = age_bands(age_at_transfer)) |>
  group_by(age_band) |>
  summarise(n = n(), true_flops = sum(true_flop), true_flop_rate = mean(true_flop),
            lost_value_rate = mean(lost_value), .groups = "drop")
rate_bar <- function(d, x, title, xlab) {
  ggplot(d, aes({{ x }}, true_flop_rate)) +
    geom_col(fill = blue, width = 0.65) +
    geom_text(aes(label = paste0(round(100 * true_flop_rate), "%\n", n_note(n))),
              vjust = -0.3, size = 3.2, lineheight = 0.9) +
    geom_hline(yintercept = mean(o$true_flop), linetype = "dashed", colour = "#666666") +
    scale_y_continuous(labels = scales::label_percent(), expand = expansion(mult = c(0, 0.25))) +
    labs(title = title, x = xlab, y = "True flop rate",
         subtitle = paste0("Dashed line = rate for all signings with an outcome (", round(100 * mean(o$true_flop), 1),
                           "%, ", n_note(nrow(o)), ")"),
         caption = paste0(src_caption, " True flop = lost resale value AND bottom third of contributions for position."))
}
p3 <- rate_bar(d3, age_band, "True flop rate by age at signing", "Age at signing")
save_fig(p3, "fig03_flop_rate_by_age", d3)

# ---- Fig 4: true flop rate by fee-premium quintile ----
d4 <- o |> filter(!is.na(fee_premium_m)) |> mutate(premium_quintile = ntile(fee_premium_m, 5)) |>
  group_by(premium_quintile) |>
  summarise(n = n(), premium_min_m = min(fee_premium_m), premium_max_m = max(fee_premium_m),
            true_flops = sum(true_flop), true_flop_rate = mean(true_flop),
            mean_value_created_m = mean(value_created_m), .groups = "drop") |>
  mutate(label = paste0("Q", premium_quintile, "\n€", round(premium_min_m, 1), "m to €", round(premium_max_m, 1), "m"))
p4 <- rate_bar(d4, label, "True flop rate by fee premium (fee minus market value at signing)",
               "Fee-premium quintile (Q1 = paid least above market value)")
save_fig(p4, "fig04_flop_rate_by_premium_quintile", d4)

# ---- Fig 5: club ranking, value created vs average squad market value ----
d5 <- ranking |> filter(ranked, !is.na(avg_squad_market_value_m)) |>
  mutate(league = factor(league_name[buying_league], levels = names(league_cols)),
         rank_value = rank(-total_value_created_m))
lab5 <- bind_rows(slice_max(d5, total_value_created_m, n = 5), slice_min(d5, total_value_created_m, n = 5))
p5 <- ggplot(d5, aes(avg_squad_market_value_m, total_value_created_m)) +
  geom_hline(yintercept = 0, colour = "#999999") +
  geom_point(aes(size = signings), colour = blue, alpha = 0.55) +
  ggrepel::geom_text_repel(data = lab5, aes(label = buying_club), size = 3, min.segment.length = 0, seed = 314) +
  scale_x_continuous(labels = scales::label_number(prefix = "€", suffix = "m", big.mark = ",")) +
  scale_y_continuous(labels = scales::label_number(prefix = "€", suffix = "m", big.mark = ","),
                     expand = expansion(mult = 0.12)) +
  scale_size_area(max_size = 6, name = "Signings") +
  labs(title = "Total value created by club vs its average squad market value",
       x = "Average squad market value in seasons it signed players",
       y = "Total value created by signings",
       caption = paste0(src_caption, " Clubs with 10+ signings with an outcome (", nrow(d5), " clubs). Labels: top and bottom 5.")) +
  theme(panel.grid.major.x = element_line())
save_fig(p5, "fig05_club_value_vs_squad_mv", d5)

# ---- Fig 6: correlation heatmap ----
var_lab <- c(value_created_m = "Value created", true_flop = "True flop", fee_m = "Fee",
             mv_at_transfer_m = "Market value at signing", fee_premium_m = "Fee premium",
             age_at_transfer = "Age", prior12_minutes = "Prior-12m minutes",
             prior12_goals = "Prior-12m goals", prior12_assists = "Prior-12m assists")
d6 <- cm |> mutate(var1 = factor(var_lab[var1], levels = var_lab),
                   var2 = factor(var_lab[var2], levels = rev(var_lab)))
p6 <- ggplot(d6, aes(var1, var2, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = sprintf("%.2f", r)), size = 3) +
  scale_fill_gradient2(low = blue, mid = grey_mid, high = red, midpoint = 0, limits = c(-1, 1), name = "r") +
  labs(title = "Correlations between signing information and outcomes", x = NULL, y = NULL,
       caption = paste0(src_caption, " Pearson r, ", n_note(nrow(o)), " signings with an outcome (pairwise complete).")) +
  theme(axis.text.x = element_text(angle = 40, hjust = 1), panel.grid = element_blank(), legend.position = "right")
save_fig(p6, "fig06_correlation_heatmap", d6, w = 7.5, h = 6)

# ---- Fig 7: value created by position (median and middle 50%) ----
d7 <- o |> group_by(position) |>
  summarise(n = n(), p25 = quantile(value_created_m, .25), median = median(value_created_m),
            p75 = quantile(value_created_m, .75), mean = mean(value_created_m), .groups = "drop")
p7 <- ggplot(d7, aes(reorder(position, median), median)) +
  geom_hline(yintercept = 0, colour = "#999999") +
  geom_linerange(aes(ymin = p25, ymax = p75), colour = blue, linewidth = 2, alpha = 0.4) +
  geom_point(colour = blue, size = 3) +
  geom_text(aes(y = p75, label = n_note(n)), hjust = -0.2, size = 3.2) +
  coord_flip(clip = "off") +
  scale_y_continuous(labels = scales::label_number(prefix = "€", suffix = "m"), expand = expansion(mult = c(0.1, 0.25))) +
  labs(title = "Value created by position: median and middle 50% of signings",
       x = NULL, y = "Value created (market value 2 years later minus fee)",
       caption = paste0(src_caption, " Dot = median; bar = 25th to 75th percentile.")) +
  theme(panel.grid.major.y = element_blank(), panel.grid.major.x = element_line())
save_fig(p7, "fig07_value_created_by_position", d7)

message("Saved 7 figures to output/figures/ and their data to output/tables/fig_data_*.csv")
