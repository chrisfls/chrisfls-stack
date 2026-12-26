# History of the picks

## How the shape came to be

- 2026-12-10 to 13: a list of jobs, each with its pick, from the maintainer's use. Jobs outside the list were guessed, and each new wording moved the misses elsewhere.
- 2026-12-14: one ladder of models and thinking levels, with a start for each kind of job and moves up or down it. Its jump rule: a model at high goes to the next one at low, and at extra high to the next one at medium. Extra high on the smaller model is for trust, low on the larger one for creativity.
- 2026-12-15: the same picks as weights on three axes, thinking, degrees and volume, plus a weight for the task. The total is the rung. This is the shape today.
- 2026-12-16: the other providers' families take the rung in the same place.

Tried and dropped: a section per model, ranges with a usual pick, and free text. Weak readers then picked the middle or the wrong model.

## Generation 5.5: Haiku 5.5, Sonnet 5.5, Opus 5.5, Fable 5.2

The families overlapped, so two totals had two picks. Jumps by the scores:

- Haiku to Sonnet: low > low, medium > low, high > medium, extra high > high
- Sonnet to Opus: low > low, medium > medium, high > medium, extra high > extra high
- Opus to Fable: low > low, medium > low, high > high, extra high > none

| Task, weight | Simple | Everyday | Judgment | Four or more places |
|---|---|---|---|---|
| Scanning, 1 | Haiku low | Haiku medium | Haiku extra high | Sonnet medium |
| Analysis, 3 | Haiku extra high | Sonnet medium | Sonnet high | Opus low |
| Changing code, 3 | Haiku extra high | Sonnet medium | Sonnet high | Opus low |
| Review, 4 | Sonnet medium | Sonnet high | Opus low | Opus medium |
| New code, 6 | Sonnet extra high | Opus medium | Opus high | Fable low |
| Planning, 7 | Opus medium | Opus high | Opus extra high | Fable medium |

The maintainer set it from use, before anyone compared scores. Against the scores:

- Right: Haiku at extra high beats Sonnet at low, 31 to 23 on the AA Index. Extra high on the smaller model beats low on the next: Sonnet over Opus on 7 of 7 benchmarks, Opus over Fable on 6 with 1 level.
- Not in the scores: Sonnet at extra high writing new code worse than Opus at low. FrontierCode has 36.5 to 14.8.
- Too early: the jump from high to low. Opus at low beat Sonnet at high on 2 of 7 only.

## Generation 5.6: Haiku 5.5, Sonnet 5.6, Opus 5.6, Fable 5.2 (today)

The overlap is gone: Sonnet at low beats every Haiku, and Opus at low every Sonnet. Haiku at high and extra high, Sonnet at extra high and all of Fable were cut. Haiku at extra high keeps one job, analysis in volume. Nine rungs are left: Haiku low and medium, Sonnet low to high, Opus low to extra high.

- Haiku to Sonnet: every level > low
- Sonnet to Opus: every level > low
- Opus to Fable: none

| Task, weight | Simple | Everyday | Judgment | Four or more places |
|---|---|---|---|---|
| Scanning, 1 | Haiku low | Haiku medium | Sonnet low | Sonnet medium |
| Analysis, 3 | Sonnet low | Sonnet medium | Sonnet high | Opus low |
| Changing code, 3 | Sonnet low | Sonnet medium | Sonnet high | Sonnet high |
| Review, 4 | Sonnet medium | Sonnet high | Opus low | Opus medium |
| New code, 5 | Sonnet high | Opus low | Opus medium | Opus high |
| Planning, 7 | Opus medium | Opus high | Opus extra high | Opus extra high |

Analysis in volume, such as the cause of each of 3,000 tickets, stays on Haiku at extra high when it only reads. The volume axis moves everyday work to the simple column and leaves simple work there, so both kinds of edits in volume go to Sonnet at low.

Exceptions that moved:

- Researching a job to rate it: Haiku high > Sonnet low, but Hydrogen stays at high on Google's models.
- Complex decisions for the user, and planning that is critical or unclear: Fable medium > Opus extra high.
- Driving a remote app: Opus low > Sonnet high.
- Original ideas: Fable low > the planning row.
- After a failure on Opus: Fable > one more thinking level.

What the maintainer corrected on the way, and the rule it became:

- Less thinking for most jobs on the same model: rejected, "we can't make the models dumber" (rule 1).
- Everyday new code on Sonnet at extra high: dropped once the scores showed Opus at low ahead for less money (rule 2).
- Fable for original ideas: dropped. Opus scored higher for less money (rules 2 and 7).
- New code at the thinking it had on 5.5: one rung down, because the new models do it better with less (rule 3).
- Edits across many places on Opus: moved to Sonnet, which had become reliable (rule 4).
- All development on Sonnet, and the hardest new code from Fable to Sonnet: too drastic. Opus is for insight, and for what is rare and matters (rule 5).
- The old picks kept for OpenAI and Google in a file of their own: rejected, because it set them aside (rule 8).
- Analysis in volume from Haiku at extra high to Sonnet at low: given back on 2026-12-25. Only the AA Index cut that level, and it does not measure many small items. In our trial, a check of 28 endpoints, Haiku found 56 of 56 mismatches at $0.03 a run, and Sonnet 54 at $0.12 (rule 2).

Check of the rules, 2026-12-25: two agents, an Opus and a Sonnet, had the 5.5 grid, the 5.6 scores and the rules, but not the 5.6 grid. Both got all 24 cells. The one exception they got wrong, original ideas, is now in rule 7. The rules were written after 5.6, though, so the next release is their first real test.
