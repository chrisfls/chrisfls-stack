# Set the right-size picks for Sonnet 5.6 and Opus 5.6

## Why

The picks in `right-size-agents` were set for Sonnet 5.5, Opus 5.5 and Fable 5.2. Sonnet 5.6 and Opus 5.6 came out on 2026-12-21, and each does the work of a larger older model. Issue #136 asks to check each pick.

The maintainer decided what may change: which model does a job, never less thinking for it on the same model. The reasons, from use:

- Opus did much of the work because Sonnet was unreliable. Sonnet is more useful now, and Opus is still needed for creativity and insight.
- Opus is now more trustworthy than Fable, and in our trial more original too, so Fable is left with no job of its own.
- Haiku at extra high did simple edits because Sonnet at low was unreliable. Sonnet at low is now the better of the two.

## What changes

- Each model family has its own kind of job, and the skill says which. `design.md` has the numbers.
  - Haiku: finding, collecting and checking, as before. It loses the simple edits, and the checks that need judgment, to Sonnet.
  - Sonnet: changing code, simple new code, and everyday reviews and analysis. It takes over from Haiku the simple edits, at low thinking. It takes over from Opus the edits across many places, at high. It keeps simple new code, at high instead of extra high.
  - Opus: new code that is not simple, and work that needs more insight or trust. It keeps planning, design, critical work, causes to trace across many places, and reviews that need judgment. It keeps everyday new code, now at low thinking, and new code that needs judgment, now at medium. It takes over from Fable the hardest new code and new ideas, at high thinking, and the hardest planning, at extra high.
  - Fable: only when the user names it. The families keep their order, so a better Fable can take jobs back.
- New code weighs 5 instead of 6, which moves its four picks one step down together. Each new pick scores higher than the old one on all seven benchmarks, because the models are new.
- After a failure on Opus, the next agent is Opus with more thinking, not Fable.
- A job that spans tasks names an example of the split: Opus to plan, Sonnet to change the code.
- The lines on OpenAI's and Google's models stay word for word, as the maintainer asked. Those models still take the pick in the same place, so there too a job moves with the ladder, such as from Sol to Terra. Two picks say what differs there, so that no job thinks less on the same model: simple edits stay on Hydrogen at extra high thinking, and new code takes one thinking level more on OpenAI's and Google's models.
- Planning's weight of 7 now names new ideas too, because without it agents rated such a job as analysis.
- The skill says what each word of the requester is worth on the thinking axis: simple or mechanical -1, everyday or ordinary 0, demanding 1. Before, agents rated ordinary new code as rote in 3 of 6 runs.

The three axes, the other task weights and the family order stay.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- `opus` and `sonnet` in Claude Code 2.1.340 start 5.5, and in 2.1.357 they start 5.6. An older Claude Code needs an update to get the models these picks were set for. Without it, new code runs on the 5.5 models at less thinking than before.
- The harness files stay as they are, as the spec requires.
