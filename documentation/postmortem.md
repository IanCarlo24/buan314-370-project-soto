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
_Carlo's ratings, in his words._

| Task | Rating | Evidence (prompt log moment) | What I had to supply or catch |
|---|---|---|---|
| 1. Brainstorming research questions | Strong partner. It came up with ideas that match my stated interests perfectly but still gave me enough room to make them my own | Dec 12 12:22 PM (four candidate questions from my background), 12:25 PM (topic chosen) | I kept the general idea |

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
