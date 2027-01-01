---
name: skill-tests
description: Use when an agent made a mistake that a skill should have prevented, when writing or running a skill's persistent or change test, or after a model update.
---

# Skill tests

Write a test only for a mistake that an agent already made. A new skill, a new rule or a rewording needs none: ship it, and test it when an agent gets it wrong.

`scripts/skill-test.sh` runs tests with `claude plugin eval`, in Claude Code only, never in Amp. Its header gives the full formats. Each layer keeps its tests in `evals/` and its results in `evals.jsonl`.

## Two kinds of test

- Persistent, `evals/<skill>.md`: `## trigger`, a request the skill should load for; `## skip`, the nearby request where it would most likely load by mistake; and `## behavior: <slug>`, a request and its `### Passes when` list, for what must stay true for good. Add a trigger or a skip only once a skill failed to load, or loaded by mistake. Runs 3 times and passes at 2. A case under that runs 9 more times, and 12 times at the merge base, and fails only when it does worse than there by more than chance.
- Change, `evals/<skill>/<YYYYMMDDTHHMMZ>.md`, from `date -u +%Y%m%dT%H%MZ`. `<skill>` is the skill's bare name, never its path: `evals/restack/`, not `evals/skills/restack/`. Runs 6 times on Haiku and passes at 4, at low effort unless its frontmatter sets `effort:`, for a reader that would run at another. It must also beat the skill at the merge base, which `run` tests too.

```markdown
---
kind: fix
expect: skip       # when the skill must not load
---

# Rebase onto the parent branch

<the prompt>

## Passes when

- says: /git rebase --onto/
- reads: restack/references/.*\.md
```

Graders: `says: /re/flags` on the last message, `trace: /re/flags` on the session, `reads: <regex>` on a Read's path, `uses: <Tool> [regex]` on a call, `judge: <question>` for a model's yes. Put `not ` before `says:` or `trace:` to pass when it does not match.

## Rules for every test

- The prompt is a typical request that never names the skill.
- Write each name, ID or amount that must look real as a tag, such as `{{made-up person: investor}}` or `{{made-up £999,999.99: balance}}`, never as a value: a reader cannot tell a made-up one from a leak. `scripts/made-up-values.sh` gives the shapes.
- The script adds a `loaded` grader to every case, except one whose prompt starts with the skill's own command, and a behavior case with an `Instructions:` line, where only what the agent does counts. Add graders only for what the skill makes the agent do. Prefer code graders over `judge:`, at most one per case.
- A test gets Read, Glob, Grep, Skill and 10 turns. Set `tools`, `disallowed_tools` or `max_turns` only when the prompt needs it.
- A test starts in the fixture repository: `evals/fixtures/repo.sh` builds a small made-up app there, with a Git history and branches. Write prompts about what it holds, and add to it only what a realistic prompt needs. A test about this plugin itself, such as one of a repository skill, sets `fixture: none` in its frontmatter to start in an empty folder.
- Before running a test, check each fact its prompt states against the fixture and the skill as they are now, such as what a branch holds, whether it is pushed, and step numbers.
- Once a fix's test passes, copy it into `## behavior:` in the pull request or commit that lands the fix, so that each new model replays the failure. Once a feature lands, copy its test there if what it checks should stay true for good.
- When a pull request closes because agents already do what it asks without it, copy its test into `## behavior:` in a commit that names the pull request. A later model that stops doing it then shows that the reason for closing no longer holds.

## When to run what

- A fix of a mistake: its change test, `skill-test.sh run evals/<skill>/<file>.md`. Rerun after every edit to the skill or the test: a result counts only for the files it ran on.
- A rewrite of a skill that has persistent cases: `skill-test.sh run <skill>`, once, when the rewrite is done.
- A model release, or a new model or effort the stack supports: `skill-test.sh run --model <full id> --effort <e> --max-cost <usd>`, then `skill-test.sh matrix`.

Commit `evals.jsonl` with the change and push it. Then run `skill-test.sh comment <PR>`, which posts a new pull request comment, never an edit of an earlier one, with only the cases run since your last one, and only those the head's test files still have. `--print` shows it without posting, and `--from-base` shows every case since the merge base, to repost after the script itself changed. The body carries no results.

The comment's headline is ✅ pass, or ❌ fail when a row fails. It has a row for each change test, by its title, each new persistent case, and each persistent case that is not ✅: result, needed (2/3 of the runs, rounded up), and before, the runs at the base of a fix or a rerun case, or the default branch's last run of a persistent case. ✅ passes, ⚠️ passes but fails more than one run beyond what before's rate predicts, so 2/3 against 3/3 is still ✅, ❌ is under needed or a fix that does not beat its base, ➖ is under needed but no worse than the default branch. A last line counts the other persistent cases.

## The check

`check-sync.sh` runs `skill-test.sh check`. It asks for no test. It checks the format of the tests there are, and that each fix test a branch adds has a copy among the persistent cases and a passing result.
