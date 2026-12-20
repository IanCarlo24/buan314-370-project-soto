# Wrangling log

Every change to rows or columns, in the order `scripts/03_build_transfers.R` applies them. Raw files in data/raw are never changed. Row counts also in output/tables/build_counts.csv.

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Kept transfers with a fee above 0 (dropped fee = 0 or missing: free moves, loans, undisclosed fees) | Unit of analysis is a paid transfer; value created needs a fee | 175,165 | 17,554 | 03_build_transfers.R |
| 2 | Kept transfers whose buying club's league in the clubs table is GB1, ES1, IT1, L1 or FR1 | Scope: Europe's top five leagues | 17,554 | 6,403 | 03_build_transfers.R |
| 3 | Kept transfer dates 2013-07-01 to 2026-07-06 (dropped earlier moves and future-dated planned moves) | Study period 2013/14 to 2025/26; appearance data start 2012/13 so prior-12-month stats exist; 2026-07-06 is the last match date | 6,403 | 6,011 | 03_build_transfers.R |
| 4 | Duplicated player_id + transfer_date: none in scope (all 118 pairs in the raw table are free/unpaid same-day moves outside scope) | Checked; no rule needed | 6,011 | 6,011 | 03_build_transfers.R / 02_audit.R |
| 5 | Kept only signings by clubs that played in a top-5 league in the season of the transfer (from league match records in games; 2026/27 rows use the clubs-table league because no matches exist yet). Approved by Carlo 2026-12-19 (decision d) | The clubs table stores each club's latest league, so second-division signings by later-promoted clubs slipped in (e.g. Brentford signing Ivan Toney in 2020) | 6,011 | 5,031 | 03_build_transfers.R |
| 6 | Added predictor and outcome columns (see codebook.md). Prior-12-month and post-2-year games, minutes, goals, assists and clean sheets set to 0 when a player has no tracked appearance. Approved by Carlo 2026-12-19 (decision e) | No tracked appearance = no recorded contribution; the source column flags untracked players | 5,031 | 5,031 | 03_build_transfers.R |
| 7 | Flagged has_outcome = transfer on or before 2024-06-30 with a valuation 18-30 months later (rows kept, not dropped; outcome analysis and models use flagged rows). Cutoff confirmed by Carlo 2026-12-19 (decision c) | Only these signings have a complete two-year window inside the data | 5,031 | 5,031 (3,771 flagged) | 03_build_transfers.R |
| 8 | Missing market value at transfer (53 flagged rows) and birth date (2 rows, Shinji Okazaki) left blank, rows kept; lm() leaves these rows out of the models (55 rows). Kept blank, approved by Carlo 2026-12-19 (decision b); setting them to 0 was considered and rejected because these are paid moves from other clubs' youth teams (median age 18.7), so 0 would be a false value | Not filled in or guessed | 5,031 | 5,031 | 03_build_transfers.R / 07_models.R |
