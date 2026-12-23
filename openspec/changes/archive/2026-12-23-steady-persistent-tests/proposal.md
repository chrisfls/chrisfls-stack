## Why

Persistent cases fail on `master` about half the time, so a pull request shows ❌ for a change that did not cause it. On 2026-12-22, 12 runs each on Haiku at low effort gave 8 passes for the `trigger` of `pre-commit-checks` and 7 for the `skip` of `writing-skills`. The transcripts show three causes:

- `keep-work-pushed` names `pre-commit-checks` near its end, far from the rule to commit. An agent that already ran the tests commits without reading it.
- The `skip` prompt of `writing-skills` mentions "the size limit" without its value. Agents load the right skill, `writing-scripts`, then open `writing-skills` only to find the number.
- The generated `loaded` grader misses a skill read in a loop, such as `for s in a b; do cat "$s/SKILL.md"; done`, because no command names the file.

## What changes

- `keep-work-pushed` says to read `pre-commit-checks` before the first commit, right after the rule to commit, even when the agent already ran the tests.
- The `skip` prompt of `writing-skills` states the limit.
- The `loaded` grader also matches the top of the skill's frontmatter in a command's output.

## Impact

- Agents in chrisfls mode read the commit checks more often, at the cost of one short file read per session that commits.
- Pull requests stop showing ❌ for these two cases.
- An agent that calls the hidden skill with the Skill tool, is refused and gives up still fails the case. This change does not fix that.
