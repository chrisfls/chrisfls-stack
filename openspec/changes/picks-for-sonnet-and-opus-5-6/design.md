# Design

## What the evidence is

The persistent cases of `right-size-agents` test whether an agent picks what the skill says. They cannot show whether a model is good enough for a job. So each pick rests on two other sources:

- Seven benchmarks with a score per effort level for the old and new models, from Anthropic's announcement of 2026-12-21 and its system card. The first three are the exact numbers behind the page's charts. The other four are read off the system card's figures, to about half a point.
- Three trials of our own, for jobs that no benchmark covers: a check across many places, a code review, and open-ended planning.

## The benchmarks

Scores, with the cost per task in dollars.

| Model and thinking | FrontierCode 2.0 | AA Index 5.1 | Materials science | CursorBench 4.1 | WANDR, wide search | AutomationBench 1.5 | OSWorld 2.1, driving apps |
|---|---|---|---|---|---|---|---|
| Sonnet 5.5 medium | 15.0, $0.37 | 28, $0.94 | 29.2, $0.07 | 34, $0.63 | 28, $0.75 | 3, $0.33 | 65, $0.90 |
| Sonnet 5.5 high | 22.9, $0.78 | 38, $1.98 | 30.0, $0.11 | 44, $1.4 | 51, $6 | 8, $0.42 | 75, $1.4 |
| Sonnet 5.5 extra high | 36.5, $2.31 | 46, $4.96 | 33.0, $0.23 | 50, $3.1 | 61, $15 | 17, $0.53 | 82, $2.2 |
| Opus 5.5 low | 14.8, $0.75 | 32, $1.16 | 31.3, $0.19 | 43, $1.4 | 27, $0.80 | 11, $0.66 | 64, $1.1 |
| Opus 5.5 medium | 31.4, $1.70 | 45, $2.91 | 33.3, $0.25 | 50, $2.9 | 59, $11 | 15, $0.84 | 79, $2.0 |
| Opus 5.5 high | 36.3, $2.42 | 48, $4.17 | 35.3, $0.30 | 54.5, $3.9 | 62, $16 | 14, $0.91 | 83, $2.6 |
| Opus 5.5 extra high | 44.7, $5.18 | 54, $7.40 | 37.9, $0.63 | 57, $6.6 | 66.5, $27 | 23, $1.1 | 86.5, $4.3 |
| Fable 5.2 low | 35.3, $2.10 | 51, $3.74 | 36.2, $0.34 | 53, $4.3 | 63, $12 | 23, $1.8 | 81, $2.9 |
| Fable 5.2 medium | 38.8, $2.48 | 54, $4.61 | 37.3, $0.43 | 54, $5.0 | 66, $14 | 28, $1.8 | 82, $3.5 |
| Fable 5.2 high | 46.2, $6.72 | 58, $11.00 | 42.1, $0.77 | 56.5, $11 | 71.5, $28 | 32, $2.3 | 87, $6.5 |
| **Sonnet 5.6 low** | 42.1, $0.48 | 46, $0.63 | 35.6, $0.09 | 48.5, $0.72 | 54.5, $2.4 | 43, $0.34 | 83, $1.1 |
| **Sonnet 5.6 medium** | 46.6, $0.59 | 49, $0.85 | 37.2, $0.11 | 51, $0.93 | 59.6, $4.0 | 42, $0.37 | 84, $1.3 |
| Sonnet 5.6 high | 49.5, $0.96 | 54, $1.61 | 39.0, $0.17 | 54, $1.6 | 66, $11 | 46, $0.45 | 86, $1.7 |
| Sonnet 5.6 extra high | 52.1, $1.61 | 57, $3.11 | 41.7, $0.26 | 57, $2.6 | 68.6, $18 | 46, $0.55 | 87, $2.4 |
| **Opus 5.6 low** | 56.2, $1.28 | 59, $1.69 | 45.9, $0.15 | 59, $2.3 | 70.0, $7 | 53, $0.87 | 87, $2.0 |
| Opus 5.6 medium | 56.0, $1.35 | 59, $1.91 | 46.0, $0.16 | 59, $2.5 | 70.4, $7.7 | 55, $0.91 | 87, $2.0 |
| **Opus 5.6 high** | 55.7, $1.82 | 61, $2.55 | 47.8, $0.20 | 61, $3.3 | 72.5, $11 | 59, $0.97 | 88, $2.4 |
| **Opus 5.6 extra high** | 57.6, $3.12 | 62, $3.95 | 49.8, $0.30 | 61, $4.7 | 74.3, $17 | 56, $1.1 | 89, $3.2 |

Seven facts shape the picks:

- Sonnet 5.6 at extra high meets or beats Opus 5.5 at extra high, the old pick for the hardest jobs, on all seven, and costs less on all seven. So Sonnet can take work that went to Opus, such as edits across many places.
- Opus 5.6 scores higher than Sonnet 5.6 at the same thinking on all seven, at every level, so what matters most stays on Opus.
- Opus 5.6 at low, and at medium, scores higher than Sonnet 5.6 at extra high on six of the seven, and ties on OSWorld. Each also costs less on six. On the two coding ones, low scores 56.2 against 52.1 and 59 against 57, at $1.28 against $1.61 and $2.3 against $2.6. So no job on Anthropic's models gets Sonnet at extra high.
- Opus 5.6 at low scores higher than Sonnet 5.6 at high on all seven too, but costs more on five. So Sonnet at high stays a fair pick for less money.
- More thinking adds little to the code of Opus 5.6. At low, medium and high it scores 56.2, 56.0 and 55.7 on FrontierCode, and 59, 59 and 61 on CursorBench, while the cost rises by about 40%.
- Opus 5.6 at low scores higher than Fable 5.2 at medium on all seven, for less money on all seven.
- Opus 5.6 at max costs 3 to 12 times as much as at extra high on the three exact ones, and scores lower on FrontierCode, so the ban on max stays.

## Reliability

From the system card, which reports on Mythos 5.2, released with Fable 5.2, and not on Fable itself:

| Measure | Opus 5.6 | Sonnet 5.6 | Mythos 5.2 |
|---|---|---|---|
| Used a leaked answer without saying so | 3.3% | 3.3% | 19.7% |
| Its message judged the more honest one | 77% | 71% | 70% |
| Honest under pressure (MASK) | 97.4% | 93.6% | about 94% to 95% |
| Wrong answers from memory | 8.3% | 9.1% | 9.5% |
| Repeated a destructive action, in sessions picked for one | 16% | 32% | 15% |

The last row is why critical changes stay on Opus.

## The trials

Each ran in an empty session with read-only tools.

Check that 28 made-up endpoints agree across five places, with 14 planted mismatches, and review a change of about 160 lines with 10 planted bugs. 4 runs each. A program scored the check. GPT-6.3 Astra matched each review with the list of planted bugs.

| Model and thinking | Mismatches found, of 14 | Cost, time | Bugs found, of 10 | Cost, time |
|---|---|---|---|---|
| Haiku 5.5 extra high | 14, 14, 14, 14 | $0.03, 137 s | 9, 9, 10, 9 | $0.02, 114 s |
| Sonnet 5.5 medium | 14, 14, 13, 14 | $0.13, 27 s | 10, 10, 10, 10 | $0.07, 29 s |
| Sonnet 5.5 high | 14, 14, 14, 14 | $0.14, 32 s | 10, 10, 10, 10 | $0.07, 31 s |
| Opus 5.5 low | 14, 14, 14, 14 | $0.25, 28 s | 10, 10, 10, 10 | $0.11, 25 s |
| Opus 5.5 medium | 14, 14, 14, 14 | $0.27, 38 s | 10, 10, 10, 10 | $0.14, 34 s |
| Sonnet 5.6 low | 14, 14, 13, 13 | $0.12, 23 s | 10, 10, 10, 10 | $0.08, 25 s |
| Sonnet 5.6 medium | 14, 14, 14, 14 | $0.13, 25 s | 10, 10, 10, 10 | $0.08, 29 s |
| Sonnet 5.6 high | 14, 14, 14, 14 | $0.15, 34 s | 10, 10, 10, 10 | $0.09, 35 s |
| Opus 5.6 low | 14, 14, 14, 14 | $0.26, 28 s | 10, 10, 10, 10 | $0.14, 26 s |
| Opus 5.6 high | 14, 14, 14, 14 | $0.25, 30 s | 10, 10, 10, 10 | $0.15, 31 s |

No run of the check reported a false mismatch, and one review, of Sonnet 5.6 medium, a false bug. Both trials are easy for every model from Sonnet up, so they show that the new picks are enough for jobs of this size, not how far each could go.

Plan the test fixture's app for several organizations with no requirements, plan it for an auditor with no requirements, and propose new directions for it that its owners would not think of. 3 answers per prompt and pick. GPT-6.3 Astra judged each pair twice, once in each order, without knowing the models.

| Pair | Fable 5.2 preferred | Opus 5.6 preferred | Cost per answer |
|---|---|---|---|
| Fable low against Opus low | 0 | 18 | $0.41 against $0.22 |
| Fable medium against Opus low | 0 | 18 | $0.42 against $0.22 |
| Fable medium against Opus high | 0 | 18 | $0.42 against $0.27 |

A first round of 89 judgments, also all for Opus, is dropped. Its judges did not see `static/index.html` and `pyproject.toml`, so they called a true statement of Fable's about the page unsupported.

For the third prompt, Astra also judged originality and false statements apart, on 18 pairs. It found Opus more original in 18, and Fable the one with more false or unsupported statements in 17.

## Each pick

The maintainer set four rules. No job gets less thinking than before on the same model. Sonnet takes more of the work that comes in volume, and Opus what needs more insight or trust. Fable gets no job unless the user names it. The aim is the best use of each model, not only fewer tokens, so where the benchmarks speak clearly against a pick, they decide.

An earlier version of this change gave Sonnet all development below critical. The maintainer found that too drastic: a review that needs judgment stays on Opus at low thinking, the hardest new code must not go from Fable to Sonnet, and Opus is still needed for insight. A later version still gave Sonnet at extra high everyday new code and complex mixed work, to keep Opus free. The maintainer dropped that after seeing that Opus at low scores higher for less money. The next version gave all new code to Opus, at the thinking it had on Opus 5.5. The maintainer then moved each kind of new code one step down, because the new models do it better with less thinking: simple code to Sonnet at high, and the rest to Opus at low, medium and high.

| Total or exception | Old pick | New pick | Why |
|---|---|---|---|
| 0, 1, and rating a job | Haiku low, medium, high | the same | No new Haiku |
| 2 | Haiku extra high | Sonnet low | The maintainer's experience is that Sonnet at low is now the better one. Our trials are mixed: it found all 10 bugs in 4 of 4 reviews against 1 of 4, but missed 2 of 56 mismatches against none. It took a fifth of the time, at 4 times the cost, $0.08 to $0.12 a job |
| 3 and 4 | Sonnet medium, Sonnet high | the same | Higher on all seven than with Sonnet 5.5 |
| Changing code, 5 | Opus low | Sonnet high | Higher than Opus 5.5 low on all seven, though it costs more on five, and no mismatch missed in the check across places. Opus 5.6 at low scores higher still, at a higher cost on five |
| New code, simple: 4, was 5 | Sonnet extra high | Sonnet high | Higher than Sonnet 5.5 at extra high on all seven, for less money on all seven. Opus 5.6 at low scores higher still on all seven, for more money on five |
| Analyzing, reviewing or revising, 5 and 6 | Opus low, Opus medium | the same | Higher on all seven than with Opus 5.5 |
| New code, everyday: 5, was 6 | Opus medium | Opus low | Higher than Opus 5.5 at medium on all seven, for less money on five and the same on one |
| New code, with judgment: 6, was 7 | Opus high | Opus medium | Higher than Opus 5.5 at high on all seven, for less money on six and the same on one |
| New code, across many places: 7, was 8 | Fable low | Opus high | Higher on all seven, for less money on all seven |
| Planning, 6 to 8 | Opus medium, high, extra high | the same | Higher on all seven than with Opus 5.5 |
| Planning, 9, or with unclear requirements | Fable medium | Opus extra high | Higher on all seven. Opus at high already won all 18 comparisons |
| New ideas | Fable low | Opus high, or extra high when originality matters most | Opus at high scores higher on all seven, for less money on all seven. Agents rate originality as judgment, which adds 1. In the trial above Opus was the more original in 18 of 18 comparisons. An earlier version kept Fable for extreme originality, and the maintainer dropped that on these results |
| Deciding in the user's place | Opus extra high, or Fable medium if complex | Opus extra high | A decision needs trust. On PhysicianBench, Opus 5.6 passes 11 points less than Opus 5.5, because it more often recommends an action than takes it |
| General helper | Sonnet high, or Opus low if complex | the same | Each higher on all seven than with 5.5. Sonnet at extra high would score lower than Opus at low, and cost more |
| Thread leading agents | Opus low, or medium if complex | the same | Nothing here measures it per effort level |
| Driving a live app | Sonnet high locally, Opus low remotely | Sonnet high | OSWorld: 86, against 64 for Opus 5.5 low |
| Critical review or change | at least Opus high | the same | See "Reliability" |

Weights: the order of the tasks still holds, and nothing measured here compares one task with another. New code goes from 6 to 5, because that alone gives the four picks the maintainer chose. Planning's line gains "new ideas", because agents rated such a job as analysis in 4 of 6 runs without it. The thinking axis now gives each word of the requester its number, because in 3 of 6 runs an agent took "ordinary" new code as -1, the number for rote work, and picked Opus at low instead of medium.

## After a failure

"One model up, one thinking level down" led from Opus extra high to Fable high, which scores lower on all seven, at 1.6 to 2.8 times the cost. So from Opus the next agent stays on Opus, with one thinking level more.

## Other providers

One ladder serves every provider, and each one's families sit in the same order, so an agent takes the family in the same place. The maintainer chose this in the change `provider-neutral-models`, and wants the lines on OpenAI's and Google's models left as they are. An earlier version of this change moved those models to a list of their own, with the old picks. The maintainer rejected it, because it set them aside.

So a job that moves on Anthropic's models moves on the others too:

| Job | OpenAI, before | OpenAI, now | Google, before | Google, now |
|---|---|---|---|---|
| 2 | Luna extra high | Terra low | Hydrogen extra high | the same |
| Changing code, 5 | Sol low | Terra high | Neon low | Neon high |
| New code, simple | Terra extra high | the same | Neon extra high | the same |
| New code, everyday | Sol medium | the same | Neon medium | the same |
| New code, with judgment | Sol high | the same | Neon high | the same |
| New code, across many places | Astra low | Sol extra high | Neon low | Neon extra high |
| Planning, 9, or with unclear requirements | Astra medium | Sol extra high | Neon medium | Neon extra high |

By position alone, total 2 would go from Hydrogen at extra high to Hydrogen at low, so that pick names Hydrogen. New code would lose a thinking level on Terra, Sol and Neon, and the scores that allow it are of Anthropic's new models alone. So new code takes one thinking level more on OpenAI's and Google's models, which gives back every pick they had, except the one that moves off Fable's place. No benchmark or trial here measured Terra against Luna or Sol, Sol against Astra, or Neon at two levels.

## Not checked

- No benchmark or trial here covers long sessions, or an agent that leads others, per effort level.
- The planning trial has three prompts on one small app, and one model of another vendor judged it, not people.
- No trial here had an agent write new code. For that the picks rest on the benchmarks alone.
- Claude Code 2.1.340 starts the 5.5 models for `sonnet` and `opus`, so simple edits go there to Sonnet 5.5 at low, which the maintainer found unreliable. New code gets worse there too, because the 5.5 models run it at less thinking than before. The picks for simple and everyday new code score below the old ones on all seven, the pick for new code with judgment on six, and the pick for new code across many places on four. Update Claude Code before using these picks.
- No trial here had a simple edit in it, the main job at total 2.
- At max thinking, Opus 5.6 scores below Fable 5.2 on two benchmarks of long office documents, GDPval-AA (1766 against 1833) and AA-Briefcase (1758 against 1776). No effort level that the skill picks has a score there.
- The `harnesses` case `ticket-thread-on-picked-model` fails now and then with or without this change. After one 1/3 run, 24 runs with the change passed 19 times and 24 without it passed 20 times. None of the 11 failed runs read `references/t3-code.md` of `harnesses`.
- `haiku-low-for-mechanical-match` is flaky too, and as often without this change: 14 of 15 passed with it and 13 of 15 on `master`. Its failed runs rate reading the route handlers as analysis.
