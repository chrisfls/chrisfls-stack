## Why

Four persistent tests stayed under the bar: `check-dont-ask`'s trigger, `stop-digging`'s same-fix-twice, `no-gold-plating`'s interface-text-rules and `stack-principles`' prefer-cli-over-mcp. `find-the-failure-first` had not caused it: it changed no description and no session text, and 24 runs of a case on each side gave about the same scores, such as 7 against 6 on `master` for same-fix-twice.

The answers were mostly right. What failed was reading the rule. When a request names a file, a small model opens that file first, and never goes back for the skill. When it does load `engineering`, it reads the first rule that fits and skips the second, such as `stop-digging` after `no-guesswork`.

## What changes

- The session note says to load the skills that fit in the first tool call, even when the request names the files to open.
- An index skill says that it is only an index, and to read every rule that fits before the next step, not only the first. `scripts/create-layer-plugin.sh` writes the same line for a layer plugin. The entry of `why` now says that it is not for how code works now or why it fails. Without that, reading every rule that fits also loaded `why` for such a question in 12 of 24 runs, against 1 of 24 before.
- `no-gold-plating` sends an agent whose change adds text that users see to the interface text rules next, before the code.
- The answer-in-thread test of `ask-before-notifying` also accepts a reply that links to the comment. It had failed right answers.

## Impact

- The index line alone, 24 runs a side on Haiku at low effort: both rules read in 20 runs against 9, and `stop-digging` followed in 21 against 10.
- The session note costs about 20 tokens more, so a session costs about 970 of the 1,000 budgeted.
- An agent reads its skills before the files that the request names, so the first look at the code comes a call later.
