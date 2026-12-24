# Set the right-size picks for Sonnet 5.6 and Opus 5.6

## Why

The picks in `right-size-agents` were set for Sonnet 5.5, Opus 5.5 and Fable 5.2. Sonnet 5.6 and Opus 5.6 came out on 2026-12-21, and each does the work of a larger older model. Issue #136 asks to check each pick.

The maintainer decided what may change: which model does a job, never less thinking for it on the same model. The reasons, from use:

- Opus did much of the work because Sonnet was unreliable. Sonnet is more useful now, and Opus is still needed for creativity and insight.
- Opus is now more trustworthy than Fable, so Fable is left with creativity alone.
- Haiku at extra high did simple edits because Sonnet at low was unreliable. Sonnet at low is now the better of the two.

## What changes

- Each model family has its own kind of job, and the skill says which. `design.md` has the numbers.
  - Haiku: finding, collecting and checking, as before. It loses the simple edits, and the checks that need judgment, to Sonnet.
  - Sonnet: changing code, and everyday reviews and analysis. It takes over from Haiku the simple edits, at low thinking. It takes over from Opus the edits across many places, at high. It loses simple new code to Opus.
  - Opus: new code, and work that needs more insight or trust. It keeps planning, design, critical work, causes to trace across many places, reviews that need judgment, and all new code that is not simple. It takes over simple new code from Sonnet, at low thinking, because it scores at least as high there for less money. It takes over from Fable the hardest new code and planning, at extra high thinking, and new ideas, at high.
  - Fable: only ideas where originality matters most and a wrong one costs little, at low thinking.
- After a failure on Opus, the next agent is Opus with more thinking, not Fable.
- A job that spans tasks names an example of the split: Opus to plan, Sonnet to change the code.
- The lines on OpenAI's and Google's models stay word for word, as the maintainer asked. Those models still take the pick in the same place, so there too a job moves with the ladder, such as from Sol to Terra. Two picks name Google's models, so that simple edits on Hydrogen, and simple new code on Neon, do not go from extra high to low thinking on the same model.
- Planning's weight of 7 now names new ideas too, because without it agents rated such a job as analysis.
- The skill says what each word of the requester is worth on the thinking axis: simple or mechanical -1, everyday or ordinary 0, demanding 1. Before, agents rated ordinary new code as rote in 3 of 6 runs.

The three axes, the task weights and the family order stay.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- `opus` and `sonnet` in Claude Code 2.1.340 start 5.5, and in 2.1.357 they start 5.6. An older Claude Code needs an update to get the models these picks were set for.
- The harness files stay as they are, as the spec requires.
