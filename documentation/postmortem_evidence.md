# Postmortem evidence (course Prompt 13.1)

Counted from the record only: `documentation/prompt_log.md` (entries by date and time, Pacific), `documentation/wrangling_log.md` and the git history. No ratings and no interpretation; Carlo writes those. "No record" means the logs are silent. Some exchanges in the project chat (outside this coding session) were not logged at the time; the one that was added afterwards is marked.

Column meanings:
- **Prompts:** prompt-log entries for the task (follow-up lines inside an entry are counted separately and marked +f).
- **Asked again / corrected:** entries where Carlo had to ask again, correct, or catch something (CAUGHT tags and repeat requests).
- **Failed first try:** checkpoints or deliverables that did not work on the first attempt.
- **Errors Carlo caught:** assistant errors that Carlo's prompt surfaced (log wording quoted).
- **Sent back:** times the task forced a return to an earlier part.

| # | Task | Prompts | Asked again / corrected | Failed first try | Errors Carlo caught (quoted from the log) | Sent back to an earlier part |
|---|---|---|---|---|---|---|
| 1 | Brainstorming research questions | 2 (Dec 12 12:22, 12:25) | No record | No record | No record. Logged limits: 12:22 "ASSIST-ERR? (shortened the interview the course asks for, which was a time trade-off)" | No record |
| 2 | Refining the problem statements | 6 (Dec 12 12:43, 12:48, 1:18, 1:24, 1:27; Dec 20 1:07) | 1 (Dec 12 1:18) | Target definition: first "overpay" target replaced (Dec 12 1:18 → 1:24) | Dec 12 1:18: "CAUGHT (my question exposed that the assistant's target definition was misleadingly named and biased against older players)" | Dec 12 1:18-1:27: target redefined, proposal updated (Part 1-2) |
| 3 | Searching for data | 5 (Dec 12 12:58, 2:00, 2:17, 2:21; Dec 19 4:08) | No record | Advanced stats and club budgets not available as planned (Dec 12 2:17: FBref removed Opta stats; Deloitte covers 20-30 clubs) | No record | Dec 19 4:08: data additions cut to squad market value only |
| 4 | Checking data viability | 4 (Dec 12 12:55, 1:01, 1:07, 1:12) | 1 (Dec 12 1:01) | No record | Dec 12 1:01: "CAUGHT (the assistant's "only 2.5% of money" framing undersold this group; my question surfaced a key finding)" | No record |
| 5 | Collecting data and recording provenance | 2 (Dec 12 12:25; Dec 19 4:00) | No record | Dec 12 12:25: assistant could not download the data | Dec 12 12:25: "ASSIST-ERR (could not download; I downloaded the zip myself)" | No record |
| 6 | Cleaning and preprocessing | 4 (Dec 19 4:00, 4:19, 4:26; Dec 20 1:07) | No record | Dec 19 4:00: scope used each club's latest league; Dec 20 1:07: club ranking grouped by name (22 clubs split) | Dec 20 1:07 (surfaced while checking Carlo's 5.5 sentence): "ASSIST-ERR (club-name grouping bug), CAUGHT". Dec 19 4:00 was found by the assistant: "caught by the assistant during the build" | Dec 19 4:00-4:19: back to the Part 2 scope (6,011 → 5,031 rows; wrangling_log step 5). Dec 20 1:07: club ranking, figure 5, report, slides and HTML rebuilt |
| 7 | Building the codebook | 0 dedicated prompts (updated within Dec 19 4:00, 4:19, 5:12, 6:18 and Dec 20 1:07) | No record | No record | No record | Dec 20 1:07: club_ranking entry rewritten after the club-ID fix |
| 8 | Exploratory analysis | 1 (Dec 20 1:48) +2f (1:50, 1:52); EDA plan first written in Dec 19 5:45 | 2 (Dec 20 1:50, 1:52) | No record | No record. Dec 20 1:50: "He used 78% because his report text still said 45 of 58; after the club-ID fix it is 45 of 56 = 80%" | No record |
| 9 | Prototyping the visualizations | 6 (Dec 19 4:30, 5:06, 5:12, 5:30; Dec 20 12:39, 12:57) | 3 (Dec 19 5:12; Dec 20 12:39, 12:57) | Figure 4 redrawn (Dec 19 5:12); figure 5 title corrected (Dec 20 12:39); slide figures re-saved without titles (Dec 20 12:57) | Dec 19 5:12: "CAUGHT (Carlo rejected the obvious draft title for figure 4)". Dec 20 12:57: "CAUGHT (Carlo spotted it)" [duplicate titles]. Dec 20 4:42 (added for traceability): "a premium doubles the risk" claim, Dec 19 project chat, "ASSIST-ERR" | Dec 19 5:12: overall flop rate corrected 21.2% → 21.4% ("ASSIST-ERR (overall flop rate first reported from the model rows)") |
| 10 | The interactive HTML report | 2 (Dec 19 5:45, 6:18) | No record | Dec 19 5:45: data-insert bug | No record. Dec 19 5:45: "ASSIST-ERR (data-insert bug caught and fixed before commit)" | No record |
| 11 | Regression models | 5 (Dec 19 5:45, 6:05, 6:14, 6:18; Dec 20 12:30) | 1 (Dec 19 6:14: Pimpong had no market value, Carlo supplied another player) | Dec 19 5:45: first model build incomplete | Dec 19 5:45 (surfaced by Carlo's rubric question): "ASSIST-ERR (the first model build missed parts the rubric requires: RMSE, classification table, model figures)" | Dec 19 5:45: models, report tables and HTML rebuilt |
| 12 | Version control and GitHub | 5 (Dec 12 1:30, 1:59, 2:35, 2:38; Dec 19 6:18) | No record | Dec 12 1:59: GitHub setup paused until gh was installed | No record | No record |
| 13 | The replication package | 1 (Dec 19 6:00) | No record | No: fresh clone reproduced 29 of 29 data and table files (replication_test.md) | No record | No record |
| 14 | The static report in LaTeX | 6 (Dec 19 5:30, 5:35, 6:39 +2f; Dec 20 9:15 +2f, 12:39, 1:07 +1f) | 4 (Dec 19 6:39, 6:42, 6:45; Dec 20 9:15) | Overleaf compile failed 3 times (Dec 19 6:39, 6:42, 6:45) | Dec 20 9:15: "CAUGHT (Brighton figure), ASSIST-ERR (my draft said "about twice")". Dec 19 6:42: "the \renewcommand fix I offered failed in Overleaf ... ASSIST-ERR" | Dec 20 12:39: coefficient table re-formatted (minutes per 1,000) |
| 15 | Preparing the presentation | 5 (Dec 19 6:00, 6:39; Dec 20 12:57, 3:54 +1f, 4:41) | 2 (Dec 20 12:57, 3:57) | Slides failed to compile (Dec 19 6:39, 6:42) | Dec 20 12:57: "CAUGHT (Carlo spotted it)" [duplicate titles] | No record |

## Early vs late prompt on a similar task (data on signings from outside the tracked leagues)

**Early (Dec 12, 12:58 PM PT, logged verbatim):**
> "well lets add info from the top 10 foreign leagues that that the top 5 uefa leagues purchase from."

**Late (Dec 20, 3:54 PM PT, logged verbatim, first bullet):**
> "Buy players from one of the leagues outside of +€1.20 in value per €1 of fee."

Carlo then edited that bullet to "leagues outside of Europe" (Dec 20, 3:54 PM, edited in the thread). After a data check it became (Dec 20, 3:57 PM): "Look beyond the top flights. Players from clubs outside the 31 top-flight leagues in our data, mostly lower divisions and reserve teams, returned +€1.20 per €1 of fee. Check the player's valuation history first, though, since some of that gain may just be a low starting valuation."
