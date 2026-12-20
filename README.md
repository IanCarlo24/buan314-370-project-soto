# Who Overpays in the Transfer Market?
### Value creation and true flops in Europe's top five leagues, 2013/14–2025/26

BUAN 314-370 · Analytics Project Research Proposal · Ian Carlo Soto

A sporting director's view of transfer spending: which kinds of signings, and which clubs, turn fees into value, and which produce *true flops* (players who lose resale value and contribute little for their position).

## Deliverables
| Deliverable | Link |
|---|---|
| Static report (PDF) | _TBD: report/static/ (source: [main.tex](report/static/main.tex); upload overleaf_upload.zip to Overleaf to compile)_ |
| Interactive report | _TBD: GitHub Pages link_ |
| Slides (PDF) | _TBD: presentation/ (source: [slides.tex](presentation/slides.tex); upload overleaf_slides_upload.zip to Overleaf to compile)_ |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Proposal | [documentation/proposal.md](documentation/proposal.md) |

## How to reproduce
Needs R (4.x) with the **tidyverse** and **ggrepel** packages. No other software.

1. Open R (or RStudio) with the project folder as the working directory.
2. Run `source("scripts/00_master.R")`. It runs the numbered scripts in order:

| Script | What it does | Main outputs |
|---|---|---|
| 01_download.R | Fetches the raw tables (or checks existing copies against the publisher's server; never overwrites data/raw) | data/raw/*.csv.gz, documentation/data_provenance.md |
| 02_audit.R | Read-only audit: sizes, key uniqueness, missing values, date ranges | documentation/data_audit.md |
| 03_build_transfers.R | Builds the analysis table (one row = one paid transfer into a top-5 league club) with predictors and two-year outcomes | data/processed/transfers_analysis.csv |
| 04_squad_value.R | Squad market value per club-season and the club ranking | data/processed/club_season_squad_value.csv, output/tables/club_ranking.csv |
| 05_explore.R | Summary tables and correlation matrix | output/tables/explore_*.csv |
| 06_figures.R | Static figures (PNG + PDF) and the data behind each | output/figures/, output/tables/fig_data_*.csv |
| 07_models.R | OLS regression (value created) and linear probability model (true flop) | output/tables/model_*.csv |
| 08_report_assets.R | Copies figures and writes LaTeX tables into the report folder, then zips it for Overleaf; same for the slides | report/static/, presentation/figures/, presentation/overleaf_slides_upload.zip |
| 09_html_data.R | Inserts the figure data (as JSON) into the hand-written interactive report | docs/index.html |

Every row change is logged in [documentation/wrangling_log.md](documentation/wrangling_log.md); every variable is defined in [documentation/codebook.md](documentation/codebook.md).

## Data
transfermarkt-datasets by David Cariboo (CC0-1.0), built from Transfermarkt. See [documentation/data_provenance.md](documentation/data_provenance.md). Raw files are not stored in this repository (one is over 100 MB); `scripts/01_download.R` fetches them.

## AI use
Built with Claude (Anthropic) as coding assistant and planning partner. See [documentation/prompt_log.md](documentation/prompt_log.md).
