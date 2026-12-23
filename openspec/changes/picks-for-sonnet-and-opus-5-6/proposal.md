# Set the right-size picks for Sonnet 5.6 and Opus 5.6

## Why

The picks in `right-size-agents` were set for Sonnet 5.5, Opus 5.5 and Fable 5.2. Sonnet 5.6 and Opus 5.6 came out on 2026-12-21, and score higher at low thinking than the older models did at extra high. So most picks now pay for thinking, or for a model, that the job no longer needs. Issue #136 asks to check each one.

## What changes

- Each pick moves to a cheaper model or thinking level that scores at least as high as the old pick on every benchmark with a score per effort level. `design.md` has the numbers.
  - Totals 3 and 4: Sonnet low, from Sonnet medium and high.
  - Totals 5 and 6: Sonnet medium, from Opus low and medium, and from Sonnet extra high for new code.
  - Total 7: Opus low, from Opus high.
  - Totals 8 and 9: Opus high, from Opus extra high and Fable medium, and from Fable low for new code.
  - The exceptions move the same way. Deciding in the user's place stays on Opus extra high.
- No job goes to Fable any more, unless the user names it. Opus 5.6 beats it on all seven benchmarks and in our planning trial, at a lower cost.
- After a failure, the next agent goes from Haiku to Sonnet medium, from Sonnet to Opus low, and from Opus to high, then extra high. "One model up, one thinking level down" would lead to weaker picks.
- The skill names the versions its picks were set for. Any other model in the place of Sonnet 5.6 or Opus 5.6 gets two thinking levels more, which gives it about the pick it had before.
- On Google's models, Hydrogen takes the Sonnet picks at low thinking, the routine end of the ladder, and Neon the rest.
- Planning's weight of 7 now names new ideas too. The Fable line covered them before.

The Haiku picks, the three axes, the task weights and the family order stay.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- `opus` and `sonnet` in Claude Code 2.1.340 start 5.5, and in 2.1.357 they start 5.6. An older Claude Code needs an update to get the models these picks were set for.
- The harness files stay as they are, as the spec requires.
