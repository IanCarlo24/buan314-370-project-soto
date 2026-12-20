# 00_master.R
# Runs the whole pipeline in order. Open the project folder in R (or RStudio)
# so the working directory is the project root, then: source("scripts/00_master.R")

set.seed(314)
scripts <- c("01_download.R", "02_audit.R", "03_build_transfers.R",
             "04_squad_value.R", "05_explore.R", "06_figures.R", "07_models.R", "08_report_assets.R",
             "09_html_data.R")
for (s in scripts) {
  message("\n==== Running ", s, " ====")
  source(file.path("scripts", s), echo = FALSE, local = new.env())
}
message("\nPipeline finished.")
