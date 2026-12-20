# Exploratory analysis plan (Part 6)

Descriptive statement: *how did transfer fees compare with what players delivered in the two seasons after the move, across position, age, fee size, where the player came from, and buying club, for paid transfers into Europe's top five leagues 2013/14-2025/26?*

Each sub-question traces to that statement. "Summary" numbers come from `output/tables/` (scripts 04-06), on the 3,771 signings with a two-year outcome unless stated. The **What I expected** and **What I found** columns are mine (Carlo) to fill in.

> NOTE (Carlo to word): _[e.g. "Because of the deadline, I wrote my expectations after seeing the first results, so they are not a true blind prediction."]_

| # | Sub-question | Variables | Summary (with counts) | Chart form | What I expected | What I found |
|---|---|---|---|---|---|---|
| 1 | How has spending on paid transfers changed over time, and which league spends most? | season_start, buying_league, fee_m | €1.4bn (2013/14) to €7.7bn (2025/26); Premier League 43% of €57.3bn; 5,031 signings (fig01, explore_spend_by_season_league.csv) | Stacked bars | | |
| 2 | How much value does the typical signing create, and how many lose value? | value_created_m, lost_value | Median value created €0.08m, mean €1.93m; 1,732 of 3,771 (46%) lost resale value; 806 (21.4%) true flops (explore_numeric_summary.csv) | Distribution / summary table | | |
| 3 | Do players from different sources create different value per euro? | source, value_created_m, fee_m | Per €1 of fee: untracked +1.20 (n=305), youth/2nd tier +0.54 (n=795), tracked league +0.10 (n=2,671) (fig02) | Horizontal bars | | |
| 4 | How does the flop rate change with age at signing? | age_at_transfer (bands), true_flop | 32% (≤21, n=810), 20% (22-24, n=1,306), 18% (25-27, n=1,036), 15% (28-30, n=438), 20% (31+, n=179) (fig03) | Bars | | |
| 5 | Does paying above market value lead to more flops, and does that depend on fee size? | fee_premium_m (quintiles), fee_m (<€5m / €5m+), true_flop | Under €5m: 12% → 37% across premium groups; €5m+: 13% → 19% (fig04) | Grouped bars (3 variables) | | |
| 6 | How do outcomes differ by fee size? | fee_m (bands), true_flop, value_created_m | Flop rate 26% (≤€5m, n=1,777), 21% (€5-15m, n=1,152), 15% (€15-30m, n=548), 5% (>€30m, n=294); median value created +€0.5m to -€9.6m (explore_outcome_by_group.csv) | Table | | |
| 7 | Which clubs create value, relative to their squad market value? | buying_club, value_created_m, squad market value | 113 clubs with 10+ signings; Lille 217%, Frankfurt 190%, Brighton 158% of squad market value; Man Utd -€630m, Chelsea -€476m; 52 of 57 smaller clubs vs 45 of 56 larger clubs positive (fig05, club_ranking.csv) | Scatter, size = signings (4 variables) | | |
| 8 | Does value created differ by position? | position, value_created_m | Median: defenders +€0.50m (n=1,195), midfielders +€0.24m (n=1,119), goalkeepers €0 (n=280), attackers -€0.25m (n=1,177) (fig07) | Dot + range | | |
| 9 | Do leagues differ in flop rate and value per euro? | buying_league, true_flop, value_created_m | Flop rate 17% LaLiga (n=585) to 26% Serie A (n=954); value per €1: Bundesliga +0.46, Premier League +0.01 (n=913) | Table | | |
| 10 | Has the flop rate changed across seasons? | season_start, true_flop | 14% (2013/14, n=155) to 23-24% (2018/19-2023/24, n≈300-500 per season) | Table | | |
| 11 | Do true flops actually play less afterwards? (check on the definition) | true_flop, post2y_minutes | Median minutes in the 2 years after: 1,130 for flops (n=806) vs 3,925 for others (n=2,965) | Table | | |
| 12 | Which facts known at signing are related to each target? | all predictors, value_created_m, true_flop | Strongest with value created: fee r=-0.26; with true flop: prior-12-month minutes r=-0.18 (fig06, explore_correlation_matrix.csv) | Heat map | | |
