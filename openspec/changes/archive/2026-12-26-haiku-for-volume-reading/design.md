# Design

## What each pick rests on

The trials are those of the change `picks-for-sonnet-and-opus-5-6`, 4 runs each. The AA Index is version 5.1. Prices are Anthropic's list prices of 2026-12-25.

| | Haiku 5.5 extra high | Sonnet 5.6 low |
|---|---|---|
| Mismatches found among 28 endpoints in five places | 56 of 56, $0.03 a run, 137 s | 54 of 56, $0.12, 23 s |
| Planted bugs found in a review | 37 of 40, $0.02 a run, 114 s | 40 of 40, $0.08, 25 s |
| AA Index | 31 | 46 |
| A million tokens in and out, prompts up to 100,000 tokens | $0.10 and $0.50 | $2 and $10 |
| The same, longer prompts | $0.50 and $2.50 | $2 and $10 |

- Analysis in volume, everyday or simple, which both come to a total of 2: Haiku at extra high. Many small items that stand alone are closest to the first trial, where it was the more exact one for a quarter of the cost. It takes about six times as long, which matters less when agents run side by side.
- The cap of 100,000 tokens: past it, Haiku's tokens cost five times as much. On Artificial Analysis's own page, Haiku at extra high costs more per task of that index than Sonnet at low, $1.33 against $0.56. Long prompts may be why, but the index does not split its costs.
- Edits in volume: Sonnet at low. We have no coding benchmark for Haiku. The skill meant this already, but "take 1 off, not below -1" read as one more off the total. An agent that got such a job picked Haiku at medium in 6 of 6 runs. With "rote work stays at -1" it picked Sonnet at low in 6 of 6.
- Rating a job: Sonnet at low scores 46 on the AA Index, and Haiku at high 26. A wrong rating gives the whole job to the wrong model. On one short read Haiku is probably cheaper, but the difference is cents.

This keeps a pick that another family beats on the one benchmark that covers both, which the requirement "No pick loses to a cheaper one" allows with a reason. The reason is the trial above.

## Not checked

- No benchmark or trial measured hundreds of items in one job. The trial had 28.
- Haiku at high was not tried on this kind of work, so no job gets it.
- OpenAI's and Google's models follow by position. Nothing here measured them.
