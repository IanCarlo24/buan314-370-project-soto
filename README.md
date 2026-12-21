# Who Overpays in the Transfer Market?
### Value creation and true flops in Europe's top five leagues, 2013/14–2025/26

BUAN 314-370 · Analytics Project · Ian Carlo Soto

A sporting director's view of transfer spending: which kinds of signings, and which clubs, turn fees into value, and which produce *true flops* (players who lose resale value and contribute little for their position).

## Deliverables
| Deliverable | Link |
|---|---|
| Static report (PDF) | [report/static/report.pdf](report/static/report.pdf) (source: [main.tex](report/static/main.tex), compiled in Overleaf from overleaf_upload.zip) |
| Interactive report | https://iancarlo24.github.io/buan314-370-project-soto/ |
| Slides (PDF) | [presentation/slides.pdf](presentation/slides.pdf) (source: [slides.tex](presentation/slides.tex), compiled in Overleaf from overleaf_slides_upload.zip) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Proposal | [documentation/proposal.md](documentation/proposal.md) |

## Problem
- **Descriptive:** how did transfer fees compare with what players delivered in the two seasons after the move (market value change, minutes, goals, assists, clean sheets), across position, age, fee size, where the player came from, and buying club?
- **Predictive:** at the moment a deal is agreed, estimate (1) value created in euros (market value ~2 years later minus fee) and (2) whether the signing will be a true flop. Both with linear regression (the second is a linear probability model).
- **Prescriptive (proposal):** which targets to sign, and up to what fee, to maximize value created within a transfer budget and the squad's position needs.

Scope: 5,031 paid transfers into clubs playing in the Premier League, LaLiga, Serie A, Bundesliga or Ligue 1 that season, 2013/14-2025/26; 3,771 signings up to 2023/24 have a two-year outcome.

## How to reproduce (from a fresh clone)
Needs **R 4.x** (built with R 4.6.1 on macOS) and the packages **tidyverse**, **jsonlite** and **ggrepel**. No other software; LaTeX compiles in Overleaf. Exact package versions: [documentation/session_info.txt](documentation/session_info.txt).

```r
install.packages(c("tidyverse", "jsonlite", "ggrepel"))  # once, if missing
source("scripts/00_master.R")  # run from the project folder; about 1 minute plus the ~70 MB download
```

`00_master.R` runs the numbered scripts in order (seed 314; nothing in the pipeline is random):

| # | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 01 | 01_download.R | Downloads the 8 raw tables, or checks existing copies against the publisher's server (never overwrites data/raw) | publisher's R2 URLs | data/raw/*.csv.gz, documentation/data_provenance.md, output/tables/data_files_manifest.csv | tidyverse |
| 02 | 02_audit.R | Read-only audit: sizes, key uniqueness, missing values, date ranges | data/raw | documentation/data_audit.md, output/tables/audit_*.csv | tidyverse |
| 03 | 03_build_transfers.R | Builds the analysis table (one row = one paid transfer) with predictors known at signing and two-year outcomes | transfers, clubs, players, player_valuations, appearances, club_games, games | data/processed/transfers_analysis.csv, club_season_league.csv, output/tables/build_counts.csv | tidyverse |
| 04 | 04_squad_value.R | Squad market value per club-season and the club ranking | player_valuations, clubs, processed data | data/processed/club_season_squad_value.csv, output/tables/club_ranking.csv | tidyverse |
| 05 | 05_explore.R | Summary tables and correlation matrix | processed data | output/tables/explore_*.csv | tidyverse |
| 06 | 06_figures.R | The 7 report figures (PNG + PDF) and the data behind each | processed data, output/tables | output/figures/fig01-07, output/tables/fig_data_*.csv | tidyverse, ggrepel |
| 07 | 07_models.R | OLS regression (value created) and linear probability model (true flop): coefficients, fit, classification, example predictions, model figures | processed data | output/tables/model_*.csv, model_equations.txt, output/figures/fig08-10 | tidyverse |
| 08 | 08_report_assets.R | Copies figures and writes LaTeX tables into the report and slide folders, then zips each for Overleaf | output/ | report/static/, presentation/ | tidyverse |
| 09 | 09_html_data.R | Inserts the figure data (JSON) into the hand-written interactive report | output/tables | docs/index.html | tidyverse, jsonlite |

Replication check: a fresh clone run from scratch on 2026-12-19 reproduced every processed data file, output table and the HTML page byte for byte ([documentation/replication_test.md](documentation/replication_test.md)).

Every row change is logged in [documentation/wrangling_log.md](documentation/wrangling_log.md); every variable is defined in [documentation/codebook.md](documentation/codebook.md); the exploration plan is in [documentation/eda_plan.md](documentation/eda_plan.md).

## Data
transfermarkt-datasets by David Cariboo (CC0-1.0), built from Transfermarkt. See [documentation/data_provenance.md](documentation/data_provenance.md). Raw files are not stored in this repository (one is over 100 MB); `scripts/01_download.R` fetches them.

## AI use
Built with Claude (Anthropic) as coding assistant and planning partner. See [documentation/prompt_log.md](documentation/prompt_log.md).
