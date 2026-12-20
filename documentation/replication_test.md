# Replication test

**Date:** 2026-12-19, 5:52 PM PT. **Machine:** macOS, R 4.6.1 (see session_info.txt).

**What was done:** cloned the public repository (github.com/IanCarlo24/buan314-370-project-soto, commit 9eb24cb) into an empty temporary folder outside the project, with no raw data, and ran `source("scripts/00_master.R")`. Run time: about 40 seconds plus the download.

**Results**
- 01_download.R downloaded all 8 raw tables; every file matched the publisher's checksum or size, with the same MD5s as the project's copies.
- Row counts: identical at every step (175,165 → 17,554 → 6,403 → 6,011 → 5,031; 3,771 with an outcome).
- **All 29 data and table files compared byte for byte were identical**: data/processed/*.csv, output/tables/* (including model coefficients, fit, classification, club ranking and every fig_data_*.csv), and docs/index.html.
- Differences, all expected: PDF figures and the Overleaf zips differ only in their embedded creation dates; data_provenance.md and data_files_manifest.csv record the new check time and "downloaded" instead of "skipped".

**Conclusion:** the pipeline reproduces from a fresh clone.
