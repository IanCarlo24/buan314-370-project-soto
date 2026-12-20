# Data audit (raw data before cleaning)

_Written by `scripts/02_audit.R` (read-only). Full missing-value table: output/tables/audit_missing.csv._

## Tables

| table | rows | cols | key | duplicate_keys | date_col | date_min | date_max |
|---|---|---|---|---|---|---|---|
| transfers | 175165 | 10 | player_id + transfer_date + from_club_id + to_club_id | 0 | transfer_date | 1993-07-01 | 2030-06-30 |
| players | 50149 | 26 | player_id | 0 | date_of_birth | 1968-07-31 | 2011-02-23 |
| player_valuations | 656301 | 6 | player_id + date | 0 | date | 2000-01-20 | 2026-06-12 |
| appearances | 1894350 | 13 | appearance_id | 0 | date | 2012-07-03 | 2026-06-28 |
| clubs | 796 | 17 | club_id | 0 |  |  |  |
| competitions | 65 | 11 | competition_id | 0 |  |  |  |
| club_games | 177916 | 11 | game_id + club_id | 0 |  |  |  |
| games | 88958 | 23 | game_id | 0 | date | 2006-06-09 | 2026-07-06 |

Key = columns that should identify one row. Duplicate keys = rows minus distinct key combinations.

## Transfers: checks that matter for scope

- Total transfer rows: 175165.
- Fee > 0: 17554; fee = 0 (free / loan / undisclosed): 96085; fee missing: 61526.
- Future-dated rows (after 2026-07-06, planned contract moves): 520.
- Rows in planned scope (fee > 0, buying club's league in clubs table is GB1/ES1/IT1/L1/FR1, 2013-07-01 to 2026-07-06): 6011.
- Whole table, player_id + transfer_date pairs that appear more than once: 118 pairs, 236 rows (mostly same-day chained moves, e.g. loan return then sale).
- In scope, player_id + transfer_date pairs that appear more than once: 0 pairs, 0 rows.
- Latest appearance date: 2026-06-28. Latest valuation date: 2026-06-12.
- Note: clubs.domestic_competition_id is the club's league in its last scraped season, not necessarily its league at the time of the transfer.

## Columns with missing values

| table | column | type | n_missing | pct_missing |
|---|---|---|---|---|
| appearances | player_name | character | 2 | 0.0 |
| club_games | own_position | numeric | 50754 | 28.5 |
| club_games | opponent_position | numeric | 50754 | 28.5 |
| club_games | own_manager_name | character | 1688 | 0.9 |
| club_games | opponent_manager_name | character | 1688 | 0.9 |
| clubs | total_market_value | logical | 796 | 100.0 |
| clubs | coach_name | character | 393 | 49.4 |
| clubs | foreigners_percentage | numeric | 60 | 7.5 |
| clubs | average_age | numeric | 38 | 4.8 |
| competitions | total_clubs | numeric | 15 | 23.1 |
| competitions | country_name | character | 12 | 18.5 |
| competitions | domestic_league_code | character | 12 | 18.5 |
| games | home_club_position | numeric | 25377 | 28.5 |
| games | away_club_position | numeric | 25377 | 28.5 |
| games | attendance | numeric | 10803 | 12.1 |
| games | home_club_formation | character | 8200 | 9.2 |
| games | away_club_formation | character | 8073 | 9.1 |
| games | competition_type | character | 1214 | 1.4 |
| games | home_club_manager_name | character | 844 | 0.9 |
| games | away_club_manager_name | character | 844 | 0.9 |
| games | referee | character | 678 | 0.8 |
| games | stadium | character | 242 | 0.3 |
| games | home_club_name | character | 86 | 0.1 |
| games | away_club_name | character | 36 | 0.0 |
| player_valuations | player_club_domestic_competition_id | character | 92973 | 14.2 |
| players | current_national_team_id | numeric | 46889 | 93.5 |
| players | international_caps | numeric | 30793 | 61.4 |
| players | international_goals | numeric | 30793 | 61.4 |
| players | agent_name | character | 23296 | 46.5 |
| players | contract_expiration_date | POSIXct | 18569 | 37.0 |
| players | market_value_in_eur | numeric | 8621 | 17.2 |
| players | highest_market_value_in_eur | numeric | 8621 | 17.2 |
| players | foot | character | 5893 | 11.8 |
| players | country_of_birth | character | 5885 | 11.7 |
| players | city_of_birth | character | 5608 | 11.2 |
| players | height_in_cm | numeric | 4365 | 8.7 |
| players | first_name | character | 3164 | 6.3 |
| players | current_club_domestic_competition_id | character | 2986 | 6.0 |
| players | current_club_name | character | 2986 | 6.0 |
| players | sub_position | character | 586 | 1.2 |
| players | country_of_citizenship | character | 269 | 0.5 |
| players | date_of_birth | POSIXct | 49 | 0.1 |
| transfers | market_value_in_eur | numeric | 68160 | 38.9 |
| transfers | transfer_fee | numeric | 61526 | 35.1 |
