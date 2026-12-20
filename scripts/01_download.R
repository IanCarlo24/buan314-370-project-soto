# 01_download.R
# Fetches the raw tables from the transfermarkt-datasets public mirror (R2)
# into data/raw/, and writes documentation/data_provenance.md.
#
# Safety rule: files in data/raw are never overwritten. If a file is already
# there and its MD5 matches the server's checksum (ETag), it is skipped.
# If it is there but differs, the script stops and asks a human to decide.

library(tidyverse)

base_url <- "https://pub-e682421888d945d684bcae8890b0ec20.r2.dev/data/"
tables   <- c("transfers", "players", "player_valuations", "appearances",
              "clubs", "competitions", "club_games", "games")
raw_dir  <- "data/raw"
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)

# Read one header (e.g. "etag") from a HEAD request, using base R only
get_header <- function(url, name) {
  h <- curlGetHeaders(url)
  line <- h[str_detect(str_to_lower(h), paste0("^", name, ":"))]
  if (length(line) == 0) return(NA_character_)
  line[length(line)] |> str_remove("^[^:]+:\\s*") |> str_remove_all('["\r\n]') |> str_trim()
}

checked_at <- format(Sys.time(), "%Y-%m-%d %H:%M %Z")
results <- list()

for (t in tables) {
  url   <- paste0(base_url, t, ".csv.gz")
  dest  <- file.path(raw_dir, paste0(t, ".csv.gz"))
  etag  <- get_header(url, "etag")          # R2 ETag = MD5 of the file
  lastm <- get_header(url, "last-modified") # when the publisher last updated it
  size_srv <- as.numeric(get_header(url, "content-length"))
  # Large files are uploaded in parts; their ETag ends in "-<parts>" and is not
  # a plain MD5. For those, compare file size instead.
  multipart <- !is.na(etag) && str_detect(etag, "-")
  same_as_server <- function(path, md5) {
    if (multipart) file.size(path) == size_srv else md5 == etag
  }

  if (file.exists(dest)) {
    local_md5 <- unname(tools::md5sum(dest))
    if (!same_as_server(dest, local_md5)) {
      stop(t, ": local file differs from the server copy. Not overwriting data/raw. ",
           "Decide by hand whether to keep the old file or archive it and re-download.")
    }
    action <- if (multipart) "already present, size matches server (skipped)" else "already present, checksum matches server (skipped)"
  } else {
    download.file(url, dest, mode = "wb", quiet = TRUE)
    local_md5 <- unname(tools::md5sum(dest))
    if (!same_as_server(dest, local_md5)) stop(t, ": downloaded file failed check")
    action <- paste("downloaded", checked_at)
  }

  # rows x columns (reads the whole file; character columns keep it fast and lossless)
  d <- read_csv(dest, col_types = cols(.default = col_character()), progress = FALSE)

  results[[t]] <- tibble(
    table = t, url = url, server_last_modified = lastm,
    size_mb = round(file.size(dest) / 1e6, 3), md5 = local_md5,
    matches_server = if (multipart) "size only (multipart ETag)" else as.character(local_md5 == etag),
    rows = nrow(d), cols = ncol(d), action = action
  )
  message(t, ": ", nrow(d), " rows x ", ncol(d), " cols - ", action)
}

prov <- bind_rows(results)
write_csv(prov, "output/tables/data_files_manifest.csv")

# ---- Write data_provenance.md ----------------------------------------------
file_rows <- prov |>
  mutate(line = str_glue("| {table}.csv.gz | {size_mb} | {rows} x {cols} | `{md5}` | {matches_server} | {server_last_modified} |")) |>
  pull(line)

md <- c(
  "# Data provenance",
  "",
  "_This file is written by `scripts/01_download.R`. Do not edit by hand; rerun the script._",
  "",
  "| Field | Value | Source / evidence |",
  "|---|---|---|",
  "| Dataset | transfermarkt-datasets | https://github.com/dcaribou/transfermarkt-datasets |",
  "| Publisher / maintainer | David Cariboo (GitHub user dcaribou) | Repository README |",
  "| Original source | Transfermarkt (transfermarkt.co.uk), collected by the maintainer's automated scraper pipeline | Repository README |",
  "| How obtained | Public files on the maintainer's Cloudflare R2 mirror, fetched by `scripts/01_download.R` (first copy downloaded by Carlo as the full zip on 2026-12-12; identical files, checksums below match the server) | This script |",
  paste0("| Download URLs | ", base_url, "&lt;table&gt;.csv.gz | This script |"),
  paste0("| Checked against server | ", checked_at, " | This script's last run |"),
  paste0("| Version | Publisher's last update ", prov$server_last_modified[1], "; match data run to early July 2026; the maintainer has paused updates | Server Last-Modified header; data_audit.md date ranges |"),
  "| License | CC0-1.0 (public domain dedication) | License label on the GitHub repository |",
  "| What it covers | Players, clubs, games, appearances, transfers and Transfermarkt market valuations, mainly for clubs in major European leagues | Repository README |",
  "| Unit of observation (raw) | transfers: one row per player move; player_valuations: one row per valuation date; appearances: one row per player per game; club_games: one row per club per game | data_audit.md |",
  "| Redistribution | Raw files are not stored in this repository (one is over 100 MB); rerun 01_download.R | .gitignore |",
  "",
  "## Files",
  "",
  "| File | Size (MB) | Rows x columns | MD5 | Matches server | Server last modified |",
  "|---|---|---|---|---|---|",
  file_rows,
  "",
  "## Known limits",
  "",
  "- Market values are Transfermarkt's crowd-informed estimates, not real prices or bids.",
  "- Transfer fees are as reported by Transfermarkt; undisclosed fees appear as missing or 0, and add-ons are usually not included.",
  "- Appearance and game coverage is limited to competitions the scraper tracks (mainly top European leagues and cups). Players coming from untracked leagues have no prior match stats.",
  "- No data dictionary is published; column meanings come from the README and column names. Anything unclear is marked UNDOCUMENTED in codebook.md.",
  "- Updates are paused, so the most recent signings (2024/25 onward) cannot yet be judged on a two-year outcome.",
  "- The data were scraped by a third party; player names are public professional figures. We analyse by player ID and do not redistribute the raw files."
)
writeLines(md, "documentation/data_provenance.md")
message("Wrote documentation/data_provenance.md")
