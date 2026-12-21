# Postmortem: the AI assistant as a partner

_Written by Carlo at the end of the project (20 December 2026). Prompt-log references are in documentation/prompt_log.md._

## 1. Where was the assistant the strongest partner?
Honestly, the most helpful part was checking the data before I committed to the topic. It saved me a lot of time, and it was reassuring to know I was taking on something meaningful rather than finding out halfway through that the data couldn't support it. It also built the whole R pipeline, and a replication test from a fresh clone matched all 29 output files. I think it did so well here because these were technical tasks with a clear right answer, which is exactly where I needed the most help.

## 2. Where did it leave the most to be desired?
The unsupported claims. It said things like "a premium doubles the risk" and that Brighton created "about twice" its squad market value, and it gave the wrong country examples for untracked leagues. This made me insecure about everything it was giving me, because I couldn't be 100% sure of anything it said. It was a little comforting that it caught itself more once I started pushing back. But that cost me extra time, because I had to keep asking questions so it would rethink the data and maybe catch other things I couldn't see myself.

## 3. A mistake I caught, and one I nearly missed
I'm proudest of catching the problem with the true flop definition. At first, the definition would have counted too many older players as flops. A lot of older players are signed to score goals or make assists, not as an investment to sell later, so their value drops with age even when they deliver exactly what the club signed them for. I caught it because I know football and knew the definition didn't match how clubs actually think about those signings. The one I nearly missed was clubs being grouped by name instead of ID, which split 22 clubs into duplicates. It only came out the day I was checking a single sentence about smaller clubs, and it would have gone into the report without that.

## 4. Early vs late prompts
At first, I had to be very specific, ask a lot of questions, and challenge a lot of what Claude gave me so it would understand what I really wanted. I knew coding and data analysis weren't my strengths, so that was where I added value: defining what we were looking for, what we were trying to say, and what the data actually meant. Later on, the assignment got way more technical, so I gave Claude much more freedom with the coding, the corrections and the careful wording needed to be transparent about the data.

## 5. What I could do without an assistant, and what I couldn't
I can now define a flop. I can also question the first picture the data gives me to get at what is actually going on, and use the data to make recommendations. What I definitely can't do is build an R pipeline or debug LaTeX. I left most of the technical work to Claude, and I couldn't have handled it on my own.

## 6. Advice for a student next term
Pick a topic you already know something about, because that's the only way you'll be able to tell when the assistant is accurate and when it isn't. Don't let the assistant decide what you're interested in or how key terms are defined, because it can make arbitrary choices that aren't fully accurate or honest to the data. Let it carry the technical work, but check every claim it makes against the numbers yourself.

## Overall
I would give my assistant an A+, and I would definitely use it the same way again. The tasks that leaned on it the most, it completed fabulously, and it was crucial for work I couldn't have done by myself. One of my own calls I'm glad I made was insisting on "squad market value" instead of "budget." Club budgets are private, and we could have only found them for the 30 or so richest clubs, which would have left out a lot of teams in the top 5 leagues. Calling squad market value a "budget" would also be inaccurate, because a squad could be worth €300m while the club only has a €100m budget. Those are two completely different things.

## Ratings by task
_Ratings and comments are Carlo's words. The Evidence column points to prompt_log.md entries (see also postmortem_evidence.md)._

| # | Task | Rating | Comment | Evidence (prompt log) |
|---|---|---|---|---|
| 1 | Brainstorming research questions | Strong partner | It mixed my interests really well, while still leaving room for me to pick a direction and contribute my own ideas. | Dec 12 12:22, 12:25 PM |
| 2 | Refining the problem statements | Useful with supervision | I had to redefine some terms so my descriptive problem statement was more exact and specific. Other than that, it was useful for defining the predictive and prescriptive problems. | Dec 12 1:18 PM (CAUGHT: target biased against older players), 1:24 PM; Dec 20 1:07 PM |
| 3 | Searching for data | Useful with supervision | It was great and time-effective at finding different data sources, but it needed some pushing to work out what that data actually meant, what to do with it, and whether it was even useful. | Dec 12 12:58, 2:17, 2:21 PM; Dec 19 4:08 PM |
| 4 | Checking data viability | Useful with supervision | It was great at checking whether my descriptive problem was viable, but there were a lot of nuances I had to bring from actually knowing soccer that the model wasn't picking up from the data. | Dec 12 1:01 PM (CAUGHT: "only 2.5% of money" framing), 1:12 PM |
| 5 | Collecting data and recording provenance | Strong partner | It was super efficient at collecting the data and recording its provenance, with my input along the way. | Dec 12 12:25 PM (I downloaded the zip); Dec 19 4:00 PM (01_download.R, data_provenance.md) |
| 6 | Cleaning and preprocessing | Useful with supervision | Very time-effective, but I had to make a lot of the calls on rows with missing or incomplete data. For example, it treated a player's origin as missing when it was really just incomplete, since we still knew if they came from an untracked league, a youth squad, or a tracked league outside the top 5. | Dec 19 4:00, 4:19, 4:26 PM (decisions b-e); Dec 20 1:07 PM (club-name bug) |
| 7 | Building the codebook | Strong partner | It handled this seamlessly on its own, without much input from me. | Updated within Dec 19 4:00 PM onward; Dec 20 1:07 PM |
| 8 | Exploratory analysis | Strong partner | There was a lot of data in front of me, and when I came in with suggestions, it was great at explaining exactly why we could or couldn't do what I had in mind, and whether it was a good idea. | Dec 12 1:07 PM (PUSHBACK); Dec 20 1:48 PM (EDA plan) |
| 9 | Prototyping the visualizations | Useful with supervision | It made rough drafts of things I wanted to add early on. Because of my own timing we didn't end up adding them, but it was great at showing what was and wasn't possible from what I proposed. | Dec 19 5:06 PM (PUSHBACK on findings 4 and 7), 5:12 PM; Dec 20 12:57 PM (CAUGHT: duplicate titles) |
| 10 | The interactive HTML report | Strong partner | This was one of the more technical parts where it was really strong. It built it mostly on its own from the data we gathered, and it would have been very hard for me to do alone. | Dec 19 5:45 PM, 6:18 PM (GitHub Pages) |
| 11 | Regression models | Strong partner | AI has been strong at math and technical work for a while now, and it did a great job producing the regression models this project needed. | Dec 19 5:45 PM (rubric gaps closed), 6:05-6:18 PM (real cases) |
| 12 | Version control and GitHub | Strong partner | It took the lead here and guided me through what it was doing. In the few times I've been in a leadership role, I really appreciated people who took initiative and told me what they were doing instead of asking. I feel like that's what Claude did most of the time. | Dec 12 1:30, 1:59, 2:35, 2:38 PM |
| 13 | The replication package | Strong partner | It did an amazing job and handled this seamlessly in the background, while I focused on the decision-making and defining the project. | Dec 19 6:00 PM (29 of 29 files identical) |
| 14 | The static report in LaTeX | Left more to be desired | When I first uploaded the zip into LaTeX, it threw a bunch of errors, so I had to catch them myself and explain them to Claude before anything worked. It was practical at fixing its own mistakes once I pointed them out, but I shouldn't have had to find them in the first place. | Dec 19 6:39, 6:42, 6:45 PM (compile errors); Dec 20 9:15 AM ("about twice") |
| 15 | Preparing the presentation | Useful with supervision | Honestly, this is the rating I'd give most AI work. It's very useful, but it needs your own input to guide where the assignment goes. What I liked is that it doesn't make every decision, it treats you as the decision maker. | Dec 19 6:00 PM; Dec 20 12:57 PM, 3:54 PM, 4:41 PM |

## Where these moments are in the prompt log
| Moment | Date | Log tag |
|---|---|---|
| Data viability check before committing to the topic | 2026-12-12 1:12 PM | KEY |
| True flop definition: Carlo's question exposed the bias against older players | 2026-12-12 1:18 PM | CAUGHT, KEY |
| "Squad market value", not "budget" | 2026-12-12 2:35 PM | CAUGHT, KEY |
| Replication test: 29 of 29 files identical | 2026-12-19 6:00 PM | — |
| "About twice" (Brighton is 1.6x) | 2026-12-20 9:15 AM, 12:39 PM | CAUGHT, ASSIST-ERR |
| Club-name grouping bug (22 clubs split) | 2026-12-20 1:07 PM | ASSIST-ERR, CAUGHT |
| "Outside Europe" / untracked-league examples corrected | 2026-12-20 3:54 PM | PUSHBACK |
