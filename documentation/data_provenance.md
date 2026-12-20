# Data provenance

_This file is written by `scripts/01_download.R`. Do not edit by hand; rerun the script._

| Field | Value | Source / evidence |
|---|---|---|
| Dataset | transfermarkt-datasets | https://github.com/dcaribou/transfermarkt-datasets |
| Publisher / maintainer | David Cariboo (GitHub user dcaribou) | Repository README |
| Original source | Transfermarkt (transfermarkt.co.uk), collected by the maintainer's automated scraper pipeline | Repository README |
| How obtained | Public files on the maintainer's Cloudflare R2 mirror, fetched by `scripts/01_download.R` (first copy downloaded by Carlo as the full zip on 2026-12-12; identical files, checksums below match the server) | This script |
| Download URLs | https://pub-e682421888d945d684bcae8890b0ec20.r2.dev/data/&lt;table&gt;.csv.gz | This script |
| Checked against server | 2026-12-19 17:53 PST | This script's last run |
| Version | Publisher's last update Sat, 05 Sep 2026 09:12:23 GMT; match data run to early July 2026; the maintainer has paused updates | Server Last-Modified header; data_audit.md date ranges |
| License | CC0-1.0 (public domain dedication) | License label on the GitHub repository |
| What it covers | Players, clubs, games, appearances, transfers and Transfermarkt market valuations, mainly for clubs in major European leagues | Repository README |
| Unit of observation (raw) | transfers: one row per player move; player_valuations: one row per valuation date; appearances: one row per player per game; club_games: one row per club per game | data_audit.md |
| Redistribution | Raw files are not stored in this repository (one is over 100 MB); rerun 01_download.R | .gitignore |

## Files

| File | Size (MB) | Rows x columns | MD5 | Matches server | Server last modified |
|---|---|---|---|---|---|
| transfers.csv.gz | 5.81 | 175165 x 10 | `21cdd99be19205ed521890c45da44235` | TRUE | Sat, 05 Sep 2026 09:12:23 GMT |
| players.csv.gz | 4.39 | 50149 x 26 | `bf46ce79e2aec6db1decce7713bb618c` | TRUE | Sat, 05 Sep 2026 09:12:22 GMT |
| player_valuations.csv.gz | 7.198 | 656301 x 6 | `087cb1d21a2469ff4a597b6ca86cced4` | TRUE | Sat, 05 Sep 2026 09:12:22 GMT |
| appearances.csv.gz | 45.254 | 1894350 x 13 | `2b39bcd2f5116aa020cdf69cbb8fe3d6` | size only (multipart ETag) | Sat, 05 Sep 2026 09:11:59 GMT |
| clubs.csv.gz | 0.051 | 796 x 17 | `f30713f2d0022ca4ecbb382cd695e389` | TRUE | Sat, 05 Sep 2026 09:12:01 GMT |
| competitions.csv.gz | 0.002 | 65 x 11 | `cc53fe35e2c82d73f57f3f5d3d8cf605` | TRUE | Sat, 05 Sep 2026 09:12:02 GMT |
| club_games.csv.gz | 2.138 | 177916 x 11 | `03a381f50511ac86e7784dd952d9f52f` | TRUE | Sat, 05 Sep 2026 09:12:01 GMT |
| games.csv.gz | 4.996 | 88958 x 23 | `9d56854283f5d47601688ffbd3baaedd` | TRUE | Sat, 05 Sep 2026 09:12:20 GMT |

## Known limits

- Market values are Transfermarkt's crowd-informed estimates, not real prices or bids.
- Transfer fees are as reported by Transfermarkt; undisclosed fees appear as missing or 0, and add-ons are usually not included.
- Appearance and game coverage is limited to competitions the scraper tracks (mainly top European leagues and cups). Players coming from untracked leagues have no prior match stats.
- No data dictionary is published; column meanings come from the README and column names. Anything unclear is marked UNDOCUMENTED in codebook.md.
- Updates are paused, so the most recent signings (2024/25 onward) cannot yet be judged on a two-year outcome.
- The data were scraped by a third party; player names are public professional figures. We analyse by player ID and do not redistribute the raw files.
