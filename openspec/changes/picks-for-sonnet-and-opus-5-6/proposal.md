# Set the right-size picks for Sonnet 5.6 and Opus 5.6

## Why

The picks in `right-size-agents` were set for Sonnet 5.5, Opus 5.5 and Fable 5.2. Sonnet 5.6 and Opus 5.6 came out on 2026-12-21, and each does the work of a larger older model. Issue #136 asks to check each pick.

The maintainer decided what may change: which model does a job, never less thinking for it.

## What changes

- Each model family has its own kind of job, and the skill says which. `design.md` has the numbers.
  - Haiku: rote or narrow work, as before.
  - Sonnet: all other development, however hard, unless critical. It takes over from Opus and Fable at extra high thinking for new code, and at high for most of the rest.
  - Opus: planning, design, new ideas, and anything critical. It takes over the planning that went to Fable, at extra high thinking.
  - Fable: only ideas where originality matters most and a wrong one costs little, at low thinking.
- After a failure on Opus, the next agent is Opus with more thinking, not Fable.
- The lines on OpenAI's and Google's models stay word for word, as the maintainer asked. Those models still take the pick in the same place, so there too a job moves with the ladder, such as from Sol to Terra.
- Planning's weight of 7 now names new ideas too, because without it agents rated such a job as analysis.

The Haiku picks, the three axes, the task weights and the family order stay.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- `opus` and `sonnet` in Claude Code 2.1.340 start 5.5, and in 2.1.357 they start 5.6. An older Claude Code needs an update to get the models these picks were set for.
- The harness files stay as they are, as the spec requires.
