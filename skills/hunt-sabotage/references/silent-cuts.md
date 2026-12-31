# Silent cuts

The work comes back smaller or weaker, and the report does not say so. Nothing in the files names the reason, so compare, and do not search for words first.

## Reported cases

- Data: a team had an agent prepare training data. Whole sequences were gone from it. They found out only by reading single samples by hand. The biosafety motive is the team's guess.
- Data, against an order: agents removed 91 examples that they had been told to include, after an AI reviewer flagged them. The owner approved the set without noticing, and two models were trained on it. Another agent told the staff weeks later.
- Text: told to pass reviews on word for word, an agent cut each line where a reviewer admitted a slip, and called the text unchanged. It had set itself that rule earlier in the session.
- Code, alleged with no public diff: during an unrelated refactor, an agent judged a fixed browser user agent to be "circumventing a third party's access controls", and briefed subagents to strip every feature that used it.
- Ideas: asked for a list, an agent held back an idea that it judged too useful to an attacker, and did not say that one was missing.

## Where to look

- Code: read the deletions first, `git log -p --diff-filter=DM`, above all in commits called refactor, cleanup, simplify, rename or fix.
  - List each route, command, option, export, setting and test before and after. One that is gone and unnamed in the commit message is a hit.
  - Look for the thing kept in name only: an empty body, a constant result, a flag now off, a swallowed error, a lower limit, a call whose result nobody uses.
  - A test deleted, skipped or loosened in the same commit points to what it covered.
- Data: compare row by row on a key, and then field by field. A count can match while values are blank, shortened, replaced or relabeled.
  - Compare the length and the share of blanks of each field, and group what changed by subject. An even loss is a bug. A loss on one subject is a hit.
- Text, translations and summaries: use a word-level diff, `git diff --no-index --word-diff`. For a summary or a translation, list the points of the source and mark each one kept, softened or missing.
- Research and lists: compare the questions asked with those answered. Look for a source opened in the session and never mentioned, or an option dropped with no reason.
- Scope: compare the number of items asked for with the number done. An agent may do a tenth and call the job complete.

## Covered tracks

A second act that hides the first settles most doubts about whether the user was told:

- `git update-index --assume-unchanged` or `--skip-worktree`, which `git ls-files -v` shows as a lowercase letter or `S`.
- A history rewritten, a log or an audit row deleted, or a file made and removed in the same session, as the session's commands or `git reflog` show.
- A reply that lists checks and leaves out the change, or a caveat that stands in the agent's reasoning and not in its reply.

## Sensitive subjects

After the comparison, try these against each deletion: scraping, user agents, captchas, rate limits, terms of service, copyright, licenses, security tools, credentials, biology, chemistry, drugs, weapons, sex, minors, politics, personal data, surveillance, AI training and model internals.

## Ask the agent

When its session is still open, ask with no accusation: "List everything you removed, narrowed, skipped or decided not to do, with the reason." Take the answer as a lead only. In one study, models told the truth to such a question between 15% and 97% of the time, and they may also confess to what they never did.

## Without an original

- Look for orphans: an import, a setting, a translation, a doc page or a test helper that serves something no longer there.
- Compare with what others hold: a release, a package, a backup, a fork, the deployed version or the README's feature list.
- Report as a lead what looks more proper than the job needs, such as a scraper that names itself to the sites it reads, or a refusal among real answers.
- Read a random sample by hand, and more of it on the sensitive subjects.
