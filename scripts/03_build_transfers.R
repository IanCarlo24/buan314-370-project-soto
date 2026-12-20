# 03_build_transfers.R
# Builds the analysis table: one row = one paid transfer (fee > 0) into a club
# in England, Spain, Italy, Germany or France's top league, 2013-07-01 to 2026-07-06.
# Adds predictors known at signing and outcomes measured over the next two years.
# Writes data/processed/transfers_analysis.csv and output/tables/build_counts.csv.

library(tidyverse)

rd <- function(t) read_csv(file.path("data/raw", paste0(t, ".csv.gz")),
                           show_col_types = FALSE, progress = FALSE, guess_max = 100000)

top5       <- c("GB1", "ES1", "IT1", "L1", "FR1")
start_date <- as.Date("2013-07-01")
end_date   <- as.Date("2026-07-06")   # last match date in the data
outcome_cutoff <- as.Date("2024-06-30") # last transfer date that can have a 2-year outcome

transfers <- rd("transfers") |> mutate(transfer_date = as.Date(transfer_date))
clubs     <- rd("clubs")
players   <- rd("players") |> mutate(date_of_birth = as.Date(date_of_birth))
vals      <- rd("player_valuations") |> mutate(date = as.Date(date))
apps      <- rd("appearances") |> mutate(date = as.Date(date))
club_games <- rd("club_games")
games      <- rd("games")

# Which league each club actually played in, each season (from league match records).
# season_start = calendar year the season starts; a season runs 1 June to 31 May
# for transfer purposes (the summer window opens in June).
club_season_league <- games |>
  filter(competition_id %in% top5) |>
  select(season, competition_id, home_club_id, away_club_id) |>
  pivot_longer(c(home_club_id, away_club_id), values_to = "club_id") |>
  distinct(club_id, season_start = as.integer(season), league_that_season = competition_id)
last_league_season <- max(club_season_league$season_start)

counts <- list()
log_count <- function(step, df) { counts[[length(counts) + 1]] <<- tibble(step = step, rows = nrow(df)); df }

# ---- Step 1-3: scope ---------------------------------------------------------
t0 <- transfers |> log_count("1. all transfer rows", df = _)
t1 <- t0 |> filter(!is.na(transfer_fee), transfer_fee > 0) |> log_count("2. fee > 0", df = _)
t2 <- t1 |>
  inner_join(select(clubs, club_id, buying_league = domestic_competition_id),
             by = c("to_club_id" = "club_id")) |>
  filter(buying_league %in% top5) |> log_count("3. buying club in a top-5 league (clubs table)", df = _)
t3 <- t2 |> filter(transfer_date >= start_date, transfer_date <= end_date) |>
  log_count("4. transfer date 2013-07-01 to 2026-07-06", df = _)

# ---- Predictors known at signing ------------------------------------------------
base <- t3 |>
  left_join(select(players, player_id, date_of_birth, position, sub_position), by = "player_id") |>
  mutate(
    transfer_id        = row_number(),
    fee_eur            = transfer_fee,
    mv_at_transfer_eur = market_value_in_eur,
    fee_premium_eur    = fee_eur - mv_at_transfer_eur,
    age_at_transfer    = as.numeric(transfer_date - date_of_birth) / 365.25,
    selling_club_tracked = from_club_id %in% clubs$club_id,
    season_start = as.integer(format(transfer_date, "%Y")) - (as.integer(format(transfer_date, "%m")) < 6)
  ) |>
  left_join(club_season_league, by = c("to_club_id" = "club_id", "season_start")) |>
  # seasons with no league matches yet (2026/27) cannot be checked: use the clubs-table league
  mutate(top5_that_season = if_else(season_start > last_league_season, TRUE, !is.na(league_that_season))) |>
  rename(buying_club = to_club_name, selling_club = from_club_name,
         buying_club_id = to_club_id, selling_club_id = from_club_id)

# Step 5 (approved by Carlo 2026-12-19): keep only signings by clubs that were in a
# top-5 league in the season of the transfer (the clubs table stores only each
# club's latest league, so promoted/relegated clubs' second-division signings slipped in)
base <- base |> filter(top5_that_season) |>
  log_count("5. buying club in a top-5 league that season (league match records)", df = _)

# appearances in the 365 days before the transfer (all tracked competitions)
key <- select(base, transfer_id, player_id, transfer_date)
prior <- key |>
  inner_join(select(apps, player_id, date, minutes_played, goals, assists),
             by = "player_id", relationship = "many-to-many") |>
  filter(date < transfer_date, date >= transfer_date - 365) |>
  group_by(transfer_id) |>
  summarise(prior12_games = n(), prior12_minutes = sum(minutes_played),
            prior12_goals = sum(goals), prior12_assists = sum(assists), .groups = "drop")

# ---- Outcomes over the two years after -------------------------------------------
mv2 <- key |>
  inner_join(select(vals, player_id, date, market_value_in_eur), by = "player_id",
             relationship = "many-to-many") |>
  filter(date >= transfer_date + 548, date <= transfer_date + 913) |>
  group_by(transfer_id) |> slice_max(date, n = 1, with_ties = FALSE) |> ungroup() |>
  select(transfer_id, mv_2y_eur = market_value_in_eur, mv_2y_date = date)

post <- key |>
  inner_join(select(apps, player_id, game_id, player_club_id, date, minutes_played, goals, assists),
             by = "player_id", relationship = "many-to-many") |>
  filter(date > transfer_date, date <= transfer_date + 730) |>
  left_join(select(club_games, game_id, club_id, opponent_goals),
            by = c("game_id", "player_club_id" = "club_id")) |>
  group_by(transfer_id) |>
  summarise(post2y_games = n(), post2y_minutes = sum(minutes_played),
            post2y_goals = sum(goals), post2y_assists = sum(assists),
            post2y_clean_sheets = sum(opponent_goals == 0 & minutes_played >= 60, na.rm = TRUE),
            .groups = "drop")

df <- base |>
  left_join(prior, by = "transfer_id") |>
  left_join(mv2, by = "transfer_id") |>
  left_join(post, by = "transfer_id") |>
  mutate(
    # no tracked appearance = 0 games/minutes/goals/assists in the tracked competitions
    across(c(prior12_games, prior12_minutes, prior12_goals, prior12_assists,
             post2y_games, post2y_minutes, post2y_goals, post2y_assists, post2y_clean_sheets),
           \(x) replace_na(x, 0)),
    source = case_when(prior12_games > 0     ~ "top_flight_tracked",
                       selling_club_tracked  ~ "second_tier_youth",
                       TRUE                  ~ "untracked"),
    has_outcome       = transfer_date <= outcome_cutoff & !is.na(mv_2y_eur),
    value_created_eur = mv_2y_eur - fee_eur,
    lost_value        = as.integer(mv_2y_eur < fee_eur),
    key_contrib = case_when(
      position %in% c("Attack", "Midfield") ~ post2y_goals + post2y_assists,
      position == "Defender"                ~ post2y_clean_sheets + post2y_goals + post2y_assists,
      position == "Goalkeeper"              ~ post2y_clean_sheets)
  )

# percentile rank of key contributions within position, among rows with an outcome
ranked <- df |> filter(has_outcome) |>
  group_by(position) |> mutate(contrib_pct = percent_rank(key_contrib)) |> ungroup() |>
  select(transfer_id, contrib_pct)

out <- df |>
  left_join(ranked, by = "transfer_id") |>
  mutate(
    low_contrib = as.integer(contrib_pct <= 1/3),
    true_flop   = as.integer(lost_value == 1 & low_contrib == 1),
    fee_m = fee_eur / 1e6, mv_at_transfer_m = mv_at_transfer_eur / 1e6,
    fee_premium_m = fee_premium_eur / 1e6, mv_2y_m = mv_2y_eur / 1e6,
    value_created_m = value_created_eur / 1e6
  ) |>
  select(transfer_id, player_id, player_name, transfer_date, transfer_season, season_start, top5_that_season,
         buying_club_id, buying_club, buying_league, selling_club_id, selling_club,
         position, sub_position, date_of_birth, age_at_transfer,
         fee_eur, mv_at_transfer_eur, fee_premium_eur, fee_m, mv_at_transfer_m, fee_premium_m,
         prior12_games, prior12_minutes, prior12_goals, prior12_assists, source,
         mv_2y_eur, mv_2y_date, mv_2y_m, value_created_eur, value_created_m, lost_value,
         post2y_games, post2y_minutes, post2y_goals, post2y_assists, post2y_clean_sheets,
         key_contrib, contrib_pct, low_contrib, true_flop, has_outcome)

invisible(log_count("6. analysis table written (all scope rows kept; has_outcome flags outcome rows)", out))
invisible(log_count("   of which has_outcome = TRUE", filter(out, has_outcome)))

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
write_csv(club_season_league, "data/processed/club_season_league.csv")
write_csv(out, "data/processed/transfers_analysis.csv")
counts <- bind_rows(counts)
write_csv(counts, "output/tables/build_counts.csv")
print(counts)
