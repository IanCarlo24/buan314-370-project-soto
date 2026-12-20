# 04_squad_value.R
# Squad market value per club and season, and the club ranking table.
# "Squad market value" = sum of Transfermarkt market values of the players at
# the club on 1 September of the season. It estimates player worth, not club
# money, so it is never called a budget.
# Writes data/processed/club_season_squad_value.csv and output/tables/club_ranking.csv.

library(tidyverse)

rd <- function(t) read_csv(file.path("data/raw", paste0(t, ".csv.gz")),
                           show_col_types = FALSE, progress = FALSE, guess_max = 100000)
vals  <- rd("player_valuations") |> mutate(date = as.Date(date))
clubs <- rd("clubs")
tr    <- read_csv("data/processed/transfers_analysis.csv", show_col_types = FALSE)

top5 <- c("GB1", "ES1", "IT1", "L1", "FR1")
seasons <- 2013:2025
stale_days <- 365  # ignore a player's latest valuation if it is older than this (retired / untracked)

squad <- map_dfr(seasons, function(s) {
  ref <- as.Date(paste0(s, "-09-01"))
  vals |>
    filter(date <= ref, date > ref - stale_days) |>
    group_by(player_id) |> slice_max(date, n = 1, with_ties = FALSE) |> ungroup() |>
    group_by(club_id = current_club_id) |>
    summarise(players_valued = n(), squad_market_value_eur = sum(market_value_in_eur), .groups = "drop") |>
    mutate(season_start = s)
}) |>
  # keep club-seasons in which the club actually played in a top-5 league
  inner_join(read_csv("data/processed/club_season_league.csv", show_col_types = FALSE) |>
               rename(league = league_that_season), by = c("club_id", "season_start")) |>
  left_join(select(clubs, club_id, club_name = name), by = "club_id") |>
  mutate(squad_market_value_m = squad_market_value_eur / 1e6) |>
  select(club_id, club_name, league, season_start, players_valued, squad_market_value_eur, squad_market_value_m)

write_csv(squad, "data/processed/club_season_squad_value.csv")

# ---- Club ranking (rows with a 2-year outcome) ---------------------------------
min_signings <- 10
ranking <- tr |>
  filter(has_outcome) |>
  left_join(select(squad, club_id, season_start, squad_market_value_eur),
            by = c("buying_club_id" = "club_id", "season_start")) |>
  # The transfers table spells some clubs two ways (e.g. "Frankfurt" / "E. Frankfurt").
  # Group by club id only, and label each club with its most common spelling.
  group_by(buying_club_id) |>
  mutate(buying_club = names(which.max(table(buying_club))),
         buying_league = names(which.max(table(buying_league)))) |>
  group_by(buying_club_id, buying_club, buying_league) |>
  summarise(
    signings              = n(),
    total_fees_m          = sum(fee_eur) / 1e6,
    total_value_created_m = sum(value_created_eur) / 1e6,
    value_per_eur_fee     = sum(value_created_eur) / sum(fee_eur),
    true_flops            = sum(true_flop),
    true_flop_rate        = mean(true_flop),
    seasons_with_squad_value = n_distinct(season_start[!is.na(squad_market_value_eur)]),
    avg_squad_market_value_m = mean(squad_market_value_eur[!duplicated(season_start)], na.rm = TRUE) / 1e6,
    .groups = "drop") |>
  mutate(value_created_pct_of_squad_mv = 100 * total_value_created_m / avg_squad_market_value_m,
         ranked = signings >= min_signings) |>
  arrange(desc(ranked), desc(value_per_eur_fee))

write_csv(ranking, "output/tables/club_ranking.csv")
message("Clubs: ", nrow(ranking), "; ranked (>= ", min_signings, " signings): ", sum(ranking$ranked))
message("Club-seasons with squad market value: ", nrow(squad))
