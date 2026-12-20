# 02_audit.R
# Read-only audit of the raw tables: size, key uniqueness, missing shares,
# date ranges. Writes documentation/data_audit.md and output/tables/audit_missing.csv.
# Nothing in data/raw is changed.

library(tidyverse)

rd <- function(t) read_csv(file.path("data/raw", paste0(t, ".csv.gz")),
                           show_col_types = FALSE, progress = FALSE, guess_max = 100000)

# table, natural key (columns that should identify a row), main date column
spec <- list(
  transfers         = list(key = c("player_id", "transfer_date", "from_club_id", "to_club_id"), date = "transfer_date"),
  players           = list(key = "player_id",                     date = "date_of_birth"),
  player_valuations = list(key = c("player_id", "date"),          date = "date"),
  appearances       = list(key = "appearance_id",                 date = "date"),
  clubs             = list(key = "club_id",                       date = NA),
  competitions      = list(key = "competition_id",                date = NA),
  club_games        = list(key = c("game_id", "club_id"),         date = NA),
  games             = list(key = "game_id",                       date = "date")
)

overview <- list(); missing <- list(); data <- list()
for (t in names(spec)) {
  d <- rd(t); data[[t]] <- d
  k <- spec[[t]]$key; dc <- spec[[t]]$date
  dups <- nrow(d) - nrow(distinct(d, across(all_of(k))))
  rng <- if (is.na(dc)) c(NA, NA) else as.character(range(as.Date(d[[dc]]), na.rm = TRUE))
  overview[[t]] <- tibble(table = t, rows = nrow(d), cols = ncol(d),
                          key = paste(k, collapse = " + "), duplicate_keys = dups,
                          date_col = dc, date_min = rng[1], date_max = rng[2])
  missing[[t]] <- tibble(table = t, column = names(d),
                         type = map_chr(d, \(x) class(x)[1]),
                         n_missing = map_int(d, \(x) sum(is.na(x))),
                         pct_missing = round(100 * n_missing / nrow(d), 1))
}
overview <- bind_rows(overview); missing <- bind_rows(missing)
write_csv(overview, "output/tables/audit_overview.csv")
write_csv(missing,  "output/tables/audit_missing.csv")

# ---- Specific checks for the transfers table --------------------------------
tr <- data$transfers
clubs <- data$clubs
top5 <- c("GB1", "ES1", "IT1", "L1", "FR1")
tr_chk <- tr |>
  mutate(transfer_date = as.Date(transfer_date)) |>
  left_join(select(clubs, club_id, domestic_competition_id), by = c("to_club_id" = "club_id"))

n_future   <- sum(tr_chk$transfer_date > as.Date("2026-07-06"), na.rm = TRUE)
n_fee_pos  <- sum(tr_chk$transfer_fee > 0, na.rm = TRUE)
n_fee_na   <- sum(is.na(tr_chk$transfer_fee))
n_fee_zero <- sum(tr_chk$transfer_fee == 0, na.rm = TRUE)
in_scope <- tr_chk |>
  filter(transfer_fee > 0, domestic_competition_id %in% top5,
         transfer_date >= as.Date("2013-07-01"), transfer_date <= as.Date("2026-07-06"))
dup_all <- tr |> count(player_id, transfer_date) |> filter(n > 1)
dup_pd <- in_scope |> count(player_id, transfer_date) |> filter(n > 1)
last_app <- max(as.Date(data$appearances$date), na.rm = TRUE)
last_val <- max(as.Date(data$player_valuations$date), na.rm = TRUE)

# ---- Write markdown ---------------------------------------------------------
tbl <- function(df) {
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, \(r) paste0("| ", paste(ifelse(is.na(r), "", trimws(r)), collapse = " | "), " |")))
}
miss_show <- missing |> filter(n_missing > 0) |> arrange(table, desc(pct_missing))

md <- c(
  "# Data audit (raw data before cleaning)",
  "",
  "_Written by `scripts/02_audit.R` (read-only). Full missing-value table: output/tables/audit_missing.csv._",
  "",
  "## Tables",
  "", tbl(overview), "",
  "Key = columns that should identify one row. Duplicate keys = rows minus distinct key combinations.",
  "",
  "## Transfers: checks that matter for scope",
  "",
  str_glue("- Total transfer rows: {nrow(tr)}."),
  str_glue("- Fee > 0: {n_fee_pos}; fee = 0 (free / loan / undisclosed): {n_fee_zero}; fee missing: {n_fee_na}."),
  str_glue("- Future-dated rows (after 2026-07-06, planned contract moves): {n_future}."),
  str_glue("- Rows in planned scope (fee > 0, buying club's league in clubs table is GB1/ES1/IT1/L1/FR1, 2013-07-01 to 2026-07-06): {nrow(in_scope)}."),
  str_glue("- Whole table, player_id + transfer_date pairs that appear more than once: {nrow(dup_all)} pairs, {sum(dup_all$n)} rows (mostly same-day chained moves, e.g. loan return then sale)."),
  str_glue("- In scope, player_id + transfer_date pairs that appear more than once: {nrow(dup_pd)} pairs, {sum(dup_pd$n)} rows."),
  str_glue("- Latest appearance date: {last_app}. Latest valuation date: {last_val}."),
  "- Note: clubs.domestic_competition_id is the club's league in its last scraped season, not necessarily its league at the time of the transfer.",
  "",
  "## Columns with missing values",
  "", tbl(miss_show |> select(table, column, type, n_missing, pct_missing))
)
writeLines(md, "documentation/data_audit.md")
message("Wrote documentation/data_audit.md")
