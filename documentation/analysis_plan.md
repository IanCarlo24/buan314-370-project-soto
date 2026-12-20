# Analysis plan (build spec for the R scripts)

All scripts in R (tidyverse), run in order by scripts/00_master.R, paths relative to the project root, seed 314 wherever anything is random.

## Scripts
| # | Script | Reads | Writes |
|---|---|---|---|
| 00 | 00_master.R | – | runs 01-07 in order |
| 01 | 01_download.R | R2 URLs below | data/raw/*.csv.gz (skip if same checksum), documentation/data_provenance.md (URL, timestamp, size, MD5, rows x cols) |
| 02 | 02_audit.R | data/raw | documentation/data_audit.md (rows, cols, key uniqueness, missing shares, date ranges per table) |
| 03 | 03_build_transfers.R | transfers, clubs, players, player_valuations, appearances, club_games | data/processed/transfers_analysis.csv |
| 04 | 04_squad_value.R | player_valuations, clubs | data/processed/club_season_squad_value.csv; club_ranking table |
| 05 | 05_explore.R | processed | output/tables/*.csv (summary tables, correlation matrix) |
| 06 | 06_figures.R | processed | output/figures/*.png and *.pdf (at least 6) + output/tables/fig_data_*.csv (data behind each figure, reused by the HTML report) |
| 07 | 07_models.R | processed | output/tables/model_value_created.csv, model_true_flop.csv, model fit stats |

Data URLs: https://pub-e682421888d945d684bcae8890b0ec20.r2.dev/data/<table>.csv.gz for transfers, players, player_valuations, appearances, clubs, competitions, club_games. Source repo: https://github.com/dcaribou/transfermarkt-datasets (CC0-1.0).

## Unit and scope (03)
- One row = one transfer with transfer_fee > 0 into a club whose domestic_competition_id is GB1, ES1, IT1, L1 or FR1.
- transfer_date between 2013-07-01 and 2026-07-06 (end of data). Future-dated rows fall outside this window.
- Duplicated player_id + transfer_date: show Carlo examples, apply the rule he approves, log it.

## Variables (03)
- At signing (predictors): fee_eur, mv_at_transfer_eur (market_value_in_eur on the transfer row), fee_premium_eur = fee - mv_at_transfer, age_at_transfer (from date_of_birth), position, sub_position, buying_league, buying_club, selling_club, transfer_season, prior12_minutes / games / goals / assists (appearances in the 365 days before transfer_date), source = top_flight_tracked (has prior-12-month appearances) / second_tier_youth (selling club in clubs table but no apps) / untracked (selling club not in clubs table).
- Outcomes (2 years after): mv_2y_eur = last valuation 548-913 days after transfer_date; value_created_eur = mv_2y - fee; lost_value = mv_2y < fee; post2y minutes, goals, assists, clean_sheets (club conceded 0 per club_games AND player minutes >= 60), within 730 days after transfer.
- key_contrib: Attack/Midfield = goals + assists; Defender = clean_sheets + goals + assists; Goalkeeper = clean_sheets. contrib_pct = percentile rank within position (among rows with an outcome). low_contrib = contrib_pct <= 1/3.
- true_flop = lost_value AND low_contrib (1/0).
- has_outcome = transfer_date <= 2024-06-30 AND mv_2y not missing. Outcome analysis and both models use has_outcome rows only; descriptive spending charts use all rows.

## Squad market value (04)
- For each club and season (season starting July 1), squad market value = sum over players whose latest valuation on or before Sept 1 of that season lists the club as current_club_id. Call it "squad market value" everywhere, never "budget".
- Club ranking (has_outcome rows): signings, total fees, total value created, value created per EUR fee, true flop rate, value created as % of average squad market value. Minimum 10 signings to be ranked.

## Models (07)
- OLS only, all has_outcome rows, no splitting, no automatic selection.
- Regression: value_created_m ~ fee_m + fee_premium_m + age + position + buying_league + source + prior12_minutes + prior12_goals + prior12_assists.
- Linear terms only unless Carlo approves a squared term (e.g. age, which looked curved in screening).
- LPM: true_flop ~ same predictors. Report share of fitted probabilities < 0 or > 1.
