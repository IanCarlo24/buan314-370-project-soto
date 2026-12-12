# Proposal (Milestone 1): Who overpays in the transfer market?

*Status: DRAFT. Carlo to review and rewrite in your own words. Screening run 2026-12-12 (read-only, Python, exploratory); final pipeline will be in R.*

## Problem statements

**Descriptive.** A club's sporting director needs to see how transfer fees compared with what players delivered in the two seasons after the move (market value change, minutes, goals and assists), across position, age, fee size, where the player came from, and buying club, for paid transfers into Europe's top five leagues (England, Spain, Italy, Germany, France) from 2013/14 to 2025/26. The aim is to learn which kinds of signings, and which clubs, create value and which produce true flops (lost resale value and low position-adjusted contribution).

**Predictive.** At the moment a deal is agreed, using only what is known then (fee, market value at transfer, age, position, previous-12-month minutes/goals/assists, where the player came from, buying league), the director wants two estimates:
- *Regression:* value created, in euros: the player's market value about two years after the transfer minus the fee paid.
- *Classification:* true flop (yes/no): the player **lost resale value** (market value about two years later below the fee) **and** was in the **bottom third of key contributions for his position** over those two years.
  - Key contributions: forwards and midfielders = goals + assists; defenders = clean sheets + goals + assists; goalkeepers = clean sheets. A clean sheet = the team conceded 0 while the player played 60+ minutes. Ranked within position.
  - Passing rate, tackles and saves are not in the data (limitation).

**Prescriptive (proposal only).** Given those predictions, which targets should the club sign, and up to what fee, to maximize expected value created, subject to a fixed transfer budget and the squad's position needs?

## Data
- Source: *transfermarkt-datasets* by David Cariboo (github.com/dcaribou/transfermarkt-datasets), built by an automated pipeline from Transfermarkt.co.uk. Downloaded by Carlo on 2026-12-12 as the full zip. Data run to June/July 2026; updates are paused.
- Tables used: transfers, players, player_valuations, appearances, clubs, competitions.
- One row = one paid transfer (fee > 0) into a top-5-league club. 6,011 rows from 2013/14 to 2025/26. 4,540 rows from 2013/14 to 2023/24 have a two-year outcome (used for both models).

## Correlation screen (n = 4,540)
| Variable | with value created (€m) | with true flop (1 = yes) | (old resale-only overpay) |
|---|---|---|---|
| Fee (€m) | **-0.25** | -0.13 | 0.19 |
| Fee premium (fee - market value) | **-0.21** | 0.01 | 0.13 |
| Age at transfer | -0.19 | -0.08 | 0.16 |
| Market value at transfer | -0.17 | -0.15 | 0.15 |
| Prior-12-month minutes | -0.08 | **-0.19** | 0.12 |
| Prior-12-month assists | -0.08 | -0.14 | 0.09 |
| From untracked club | 0.04 | 0.05 | -0.11 |

True flop rate: 17.1%. By age: 25% (21 and under), 16% (22-24), 15% (25-27), 13% (28-30), 18% (31+). The resale-only version was 76% for 31+, because older players lose value but most still play and contribute (60% played 3,000+ minutes).

Group averages (checking that it is not a few extreme rows):
- **Age:** overpay rate 38% for age 21 and under, 37% for 22-24, 43% for 25-27, 57% for 28-30, **76% for 31+**.
- **Fee premium quintile:** overpay rate 37% / 32% / 46% / 49% / **58%** from lowest to highest premium.
- The relationships are curved (rising sharply at the extremes), so linear correlations understate them.
- Note: fee appears inside the value-created definition, so part of the fee correlation is arithmetic, not insight.

## Viability scorecard
| Criterion | Score | Evidence / resolution |
|---|---|---|
| Access | Pass | Free public zip, downloaded by Carlo 2026-12-12. |
| License | Pass | Repository labelled "CC0-1.0 license" on GitHub. Raw files won't be reposted anyway (one file is over 100 MB); the repo ships a download script. |
| Relevance | Pass | Fee, goals, assists, clean sheets (built from club_games), market value at transfer, later valuations (outcome), match stats, age and position are all present. Both targets can be built. |
| Granularity | Pass (check) | Row = transfer. 118 duplicated player + date pairs to resolve in cleaning. 445 future-dated rows to exclude. |
| Size | Pass | 4,540 modelling rows; about 6,000 descriptive rows. |
| Variable mix | Pass | Numeric: fee, market value, age, prior minutes/goals/assists, height. Categorical: position, buying league, source, overpay (binary). |
| Correlation | Pass, with concern | Value created: fee -0.25, fee premium -0.21. True flop: strongest is prior minutes at -0.19, roughly at the 0.2 line. Group averages show strong curved patterns (age, premium). Resolution: report the group patterns and note in limitations that a straight-line model misses curvature. |
| Documentation | Concern | No formal data dictionary. The README has table descriptions and an ER diagram. Resolution: build our own codebook and mark anything unclear UNDOCUMENTED. |
| Provenance | Pass, with concern | Collected from Transfermarkt by the dcaribou pipeline. Market values are Transfermarkt's crowd-informed estimates, not real prices. Stated as a limitation. |
| Privacy and ethics | Concern | Player names are public professional figures. The data were scraped by a third party, not by us. Resolution: use player IDs in the analysis, show names only for well-known examples, and don't redistribute the raw data. |
| Room to grow | Pass, with concern | Levers (whom to buy, how much to pay) are in the data. Club finances and squad needs are not in the data. Planned addition: **squad market value** per club-season (sum of players' Transfermarkt values), used to compare clubs of different size. Always called "squad market value", never "budget": it estimates player worth, not club money. |

**Recommendation: GO.** (Decision is Carlo's.)

## Known limitations so far
- Signings after 2023/24 have no two-year outcome yet, so they are excluded from the outcome measures.
- 33% of signings lack pre-transfer stats (second tiers, youth teams, untracked leagues). They're flagged by the `source` column, not dropped.
