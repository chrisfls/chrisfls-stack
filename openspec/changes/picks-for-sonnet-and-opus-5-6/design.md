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

Four facts shape the ladder:

- Sonnet 5.6 above medium competes with Opus 5.6 low and loses. High scores lower on all seven, at 0.5 to 1.6 times the cost. Extra high costs more on six of the seven, and scores lower on all but OSWorld, where they tie. So no pick uses Sonnet above medium.
- Opus 5.6 at medium scores the same as at low, within 2 points, and costs up to 13% more. So no pick uses Opus medium.
- Opus 5.6 at low scores higher than Fable 5.2 at medium on all seven, for less money on all seven.
- Opus 5.6 at max costs 3 to 12 times as much as at extra high on the three exact ones, and scores lower on FrontierCode, so the ban on max stays.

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

Plan the test fixture's app for several organizations with no requirements, plan it for an auditor with no requirements, and propose new directions for it. 3 answers per prompt and pick. GPT-6.3 Astra judged each pair twice, once in each order, without knowing the models. Gemini Helium did the same for 35 of its 54 pairs, until a quota ended its runs.

| Pair | Fable 5.2 preferred | Opus 5.6 preferred | Cost per answer |
|---|---|---|---|
| Fable low against Opus low | 0 | 30 | $0.41 against $0.22 |
| Fable medium against Opus low | 0 | 30 | $0.42 against $0.22 |
| Fable medium against Opus high | 0 | 29 | $0.42 against $0.27 |

## Each pick

The rule from issue #136: change a pick only when the new model meets the old pick's bar at a lower tier. The bar is the old pick's score on each of the seven benchmarks.

| Total or exception | Old pick | New pick | Why |
|---|---|---|---|
| 0 to 2, and rating a job | Haiku | the same | No new Haiku. Haiku extra high missed a planted bug in 3 of 4 reviews, so it does not take over total 3 |
| 3 | Sonnet medium | Sonnet low | Higher on all seven |
| 4 | Sonnet high | Sonnet low | Higher on all seven, and all bugs found |
| 5 | Opus low | Sonnet medium | Low is higher on all seven too, but missed a mismatch in 2 of 4 checks across places, which is what makes most jobs a 5. Medium missed none, as Opus 5.5 low |
| 5, new code | Sonnet extra high | Sonnet medium | Higher on both coding benchmarks, so the exception goes |
| 6 | Opus medium | Sonnet medium | Higher on all seven. Low falls short on CursorBench and WANDR |
| 7 | Opus high | Opus low | Higher on all seven. Sonnet falls short on CursorBench up to high |
| 8 | Opus extra high | Opus high | Low meets the bar. High still costs less than the old pick on all seven, and scores higher on six than low does, which is worth it for the hardest jobs |
| 8, new code | Fable low | Opus high | As above, so the exception goes |
| 9 | Fable medium | Opus high | As above, and preferred in 29 of 29 plans |
| Finding where work stands | Sonnet medium | Sonnet low | As total 3 |
| Deciding in the user's place | Opus extra high, or Fable medium | Opus extra high | Kept on purpose. On PhysicianBench, Opus 5.6 passes 11 points less than Opus 5.5, because it more often recommends an action than takes it |
| General helper | Sonnet high, or Opus low | Sonnet medium, or Opus low | Its work can reach a total of 6 |
| Thread leading agents | Opus low, or medium | Opus low | Medium scores no higher |
| Driving a live app | Sonnet high locally, Opus low remotely | Sonnet low | OSWorld: 83, against 75 and 64 |
| Critical review or change | at least Opus high | the same | Safety over cost, and it costs less than before |

Weights: the order of the tasks still holds, and nothing measured here compares one task with another. The ladder absorbs the change instead. Planning's line gains "new ideas", because without the Fable line for creative work, agents rated such a job as analysis in 4 of 6 runs.

## After a failure

"One model up, one thinking level down" led from Opus extra high to Fable high, which scores lower on all seven, at 1.6 to 2.8 times the cost. From Haiku extra high it led to Sonnet high, which no pick uses any more. So the rule names the next pick for each model.

## Other providers and older models

Picks reach other providers by position, at the thinking picked. The lower thinking comes from Sonnet 5.6 and Opus 5.6 alone, so passing it on would give Sol or Opus 5.5 too little. Two levels more, up to extra high, brings back about the old picks:

| Total | New pick | Two levels more | Old pick |
|---|---|---|---|
| 3 | Sonnet low | Sonnet high | Sonnet medium |
| 4 | Sonnet low | Sonnet high | Sonnet high |
| 5 | Sonnet medium | Sonnet extra high | Opus low, Sonnet extra high for new code |
| 6 | Sonnet medium | Sonnet extra high | Opus medium |
| 7 | Opus low | Opus high | Opus high |
| 8 | Opus high | Opus extra high | Opus extra high, Fable low for new code |
| 9 | Opus high | Opus extra high | Fable medium |

Sonnet 5.5 extra high and Opus 5.5 medium score within about 5 points of each other on the first five benchmarks. GPT-6.2 Sol extra high and GPT-6.3 Astra medium score 39.8 and 35.3 on FrontierCode, and 52 and 54 on the AA Index.

For Google, the maintainer split Sonnet's place between Hydrogen, for the routine end of the ladder, and Neon, where judgment starts. The routine end is now Sonnet low, so the split moves there. Total 4 goes from Neon to Hydrogen.

## Not checked

- No benchmark or trial here covers long sessions, or an agent that leads others, per effort level.
- The planning trial has three prompts on one small app, and models judged it, not people.
- At max thinking, Opus 5.6 scores below Fable 5.2 on two benchmarks of long office documents, GDPval-AA (1766 against 1833) and AA-Briefcase (1758 against 1776). No effort level that the skill picks has a score there.
- The `harnesses` case `ticket-thread-on-picked-model` fails now and then with or without this change. After one 1/3 run, 24 runs with the change passed 19 times and 24 without it passed 20 times. None of the 11 failed runs read `references/t3-code.md` of `harnesses`.
