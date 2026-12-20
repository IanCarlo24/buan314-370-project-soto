# Codebook

Processed file: `data/processed/transfers_analysis.csv` (one row = one paid transfer into a top-5 league club). Built by `scripts/03_build_transfers.R` unless noted. Raw column meanings come from the transfermarkt-datasets README and column names; the source publishes no formal data dictionary, so anything it does not explain is marked UNDOCUMENTED.

## transfers_analysis.csv

| Variable | Type | Definition | Units / values | Source table | Created in script |
|---|---|---|---|---|---|
| transfer_id | integer | Row identifier assigned in our build | 1..n | – | 03 |
| player_id | integer | Transfermarkt player ID | ID | transfers | raw |
| player_name | text | Player name | text | transfers | raw |
| transfer_date | date | Date of the move as listed by Transfermarkt | YYYY-MM-DD | transfers | raw |
| transfer_season | text | Season label as listed by Transfermarkt | e.g. "23/24" | transfers | raw |
| season_start | integer | Year the season starts; a transfer from 1 June belongs to the season starting that year | e.g. 2023 = 2023/24 | derived from transfer_date | 03 |
| top5_that_season | logical | Buying club played in a top-5 league that season (from league match records); 2026/27 rows use the clubs-table league because no matches exist yet | TRUE/FALSE | games | 03 |
| buying_club_id / buying_club | integer / text | Club the player joined (renamed from to_club_id / to_club_name) | ID / name | transfers | 03 (rename) |
| buying_league | text | Buying club's domestic league in the clubs table (its league in its last scraped season) | GB1 England, ES1 Spain, IT1 Italy, L1 Germany, FR1 France | clubs.domestic_competition_id | 03 |
| selling_club_id / selling_club | integer / text | Club the player left (renamed from from_club_id / from_club_name) | ID / name | transfers | 03 (rename) |
| position | text | Player's main position (Transfermarkt's latest profile, not necessarily at signing) | Attack, Midfield, Defender, Goalkeeper | players | raw |
| sub_position | text | Detailed position | e.g. Centre-Forward | players | raw |
| date_of_birth | date | Date of birth | date | players | raw |
| age_at_transfer | number | (transfer_date - date_of_birth) / 365.25 | years | derived | 03 |
| fee_eur / fee_m | number | Transfer fee paid (transfer_fee). Whether add-ons are included is UNDOCUMENTED | EUR / EUR millions | transfers | 03 (rename, m = /1e6) |
| mv_at_transfer_eur / mv_at_transfer_m | number | Transfermarkt market value listed on the transfer row (market_value_in_eur). Exact valuation date is UNDOCUMENTED | EUR / EUR millions | transfers | 03 |
| fee_premium_eur / fee_premium_m | number | fee - market value at transfer (positive = paid above market value) | EUR / EUR millions | derived | 03 |
| prior12_games, prior12_minutes, prior12_goals, prior12_assists | number | Appearances, minutes, goals, assists in tracked competitions in the 365 days before transfer_date; 0 when no tracked appearance | counts | appearances | 03 |
| source | text | Where the player came from: top_flight_tracked = has prior-12-month tracked appearances; second_tier_youth = selling club is in the clubs table but no tracked appearances (youth/reserves/second tier); untracked = selling club not in the clubs table | 3 levels | derived | 03 |
| mv_2y_eur / mv_2y_m | number | Last Transfermarkt valuation dated 548-913 days (18-30 months) after transfer_date | EUR / EUR millions | player_valuations | 03 |
| mv_2y_date | date | Date of that valuation | date | player_valuations | 03 |
| value_created_eur / value_created_m | number | **Regression target.** mv_2y - fee | EUR / EUR millions | derived | 03 |
| lost_value | 0/1 | 1 if mv_2y < fee | 0/1 | derived | 03 |
| post2y_games, post2y_minutes, post2y_goals, post2y_assists | number | Tracked appearances, minutes, goals, assists in the 730 days after transfer_date; 0 when none | counts | appearances | 03 |
| post2y_clean_sheets | number | Games in the 730 days after where the player's club conceded 0 and he played 60+ minutes | count | appearances + club_games | 03 |
| key_contrib | number | Attack/Midfield: goals + assists; Defender: clean sheets + goals + assists; Goalkeeper: clean sheets (all post-2y) | count | derived | 03 |
| contrib_pct | number | Percentile rank (dplyr::percent_rank) of key_contrib within position, among has_outcome rows; ties share the lowest rank | 0-1 | derived | 03 |
| low_contrib | 0/1 | 1 if contrib_pct <= 1/3 | 0/1 | derived | 03 |
| true_flop | 0/1 | **Classification target.** 1 if lost_value = 1 AND low_contrib = 1 | 0/1 | derived | 03 |
| has_outcome | logical | transfer_date <= 2024-06-30 AND mv_2y not missing. Outcome analysis and both models use these rows only | TRUE/FALSE | derived | 03 |

## club_season_squad_value.csv (scripts/04_squad_value.R)

| Variable | Type | Definition | Units / values | Source table | Created in script |
|---|---|---|---|---|---|
| club_id, club_name | integer / text | Club | ID / name | clubs | 04 |
| league | text | League the club played in that season | GB1, ES1, IT1, L1, FR1 | games | 04 |
| season_start | integer | Season start year | 2013-2025 | – | 04 |
| players_valued | integer | Players whose latest valuation on or before 1 Sept of the season (and within the previous 365 days) lists this club as current club. Whether loaned-out players are listed under the parent club is UNDOCUMENTED | count | player_valuations | 04 |
| squad_market_value_eur / _m | number | **Squad market value** = sum of those players' market values. An estimate of player worth, not club money; never called a budget | EUR / EUR millions | player_valuations | 04 |

## club_ranking.csv (scripts/04_squad_value.R; has_outcome rows)
One row per buying club (grouped by buying_club_id). The transfers table spells some clubs two ways (e.g. "Frankfurt" / "E. Frankfurt"); buying_club is the club's most common spelling among its signings. Before 2026-12-20 the ranking grouped by name as well, which split 22 clubs into two rows.

| Variable | Definition |
|---|---|
| signings | Number of signings with an outcome |
| total_fees_m, total_value_created_m | Sums, EUR millions |
| value_per_eur_fee | total value created / total fees |
| true_flops, true_flop_rate | Count and share of signings that were true flops |
| avg_squad_market_value_m | Average squad market value over the seasons in which the club made those signings |
| value_created_pct_of_squad_mv | 100 x total value created / average squad market value |
| ranked | TRUE if signings >= 10 (minimum to be ranked) |

## Figure data (output/tables/fig_data_*.csv, scripts/06_figures.R)

| Variable | Definition |
|---|---|
| premium_quintile | Fee-premium quintile (1 = lowest premium) among has_outcome rows with a known premium; dplyr::ntile |
| fee_size | "Fee under €5m" or "Fee €5m or more" (fig04 only); the €5m split was chosen to separate cheap and expensive signings, approved by Carlo 2026-12-19 |

## Model outputs (scripts/07_models.R)

| Output | Definition |
|---|---|
| model_fit_stats.csv: rmse | Root mean squared error = typical prediction error, in the target's units (EUR m; probability for the LPM) |
| model_classification.csv | Predicted vs actual true flop at two cutoffs: 0.5 (course rule) and the share of flops. Prediction = 1 if fitted probability >= cutoff |
| model_example_predictions.csv | Predictions for example signings bought at market value (premium 0) from a tracked league, with median prior-12-month stats of tracked-league signings |
| model_equations.txt | Fitted equations with all coefficients |
| model_real_cases.csv | Predictions for two real signings made after the data ends (Otávio to Frankfurt, N'Guessan to Liverpool), with the inputs' sources and the flop rate and median value created of similar past signings (cmp_*) |
