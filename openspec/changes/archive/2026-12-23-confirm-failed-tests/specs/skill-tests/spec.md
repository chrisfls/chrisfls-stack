## ADDED Requirements

### Requirement: A failed case runs again

When `scripts/skill-test.sh run` runs persistent cases without `--runs`, it SHALL run each case that passes under 2 of its 3 runs 9 more times, and count all 12. It SHALL also run the case 12 times in the plugin as it is at the merge base with the default branch, with the branch's test. It SHALL leave out those base runs for a case that the merge base does not have, and when nothing but tests changed since the merge base.

#### Scenario: A set number of runs

- WHEN `scripts/skill-test.sh run --runs 24` runs
- THEN each case runs 24 times and passes at 16, with no second round

### Requirement: A rerun case fails only when the branch made it worse

A case that ran again SHALL pass at 8 of 12. Under that, it SHALL fail only when it has no base runs, or passes fewer of its runs than the base by more than chance: a one-sided Fisher exact test under 0.05.

#### Scenario: An unlucky case

- GIVEN a trigger case that passes about 8 of 10 runs, on a branch that does not touch what it tests
- WHEN it passes 1 of its first 3 runs, 6 of 9 more, and 9 of 12 at the merge base
- THEN it passed 7 of 12, which is not worse than the base by more than chance
- AND the run does not fail, and the comment shows ➖ with "9/12 at base"

#### Scenario: A case the branch broke

- GIVEN a branch that changes a skill's description so that its trigger case no longer loads it
- WHEN the case passes 0 of 12 runs, and 12 of 12 at the merge base
- THEN the run fails, and the comment shows ❌

#### Scenario: A case new to the branch

- GIVEN a persistent case that the merge base does not have
- WHEN it passes 5 of 12 runs
- THEN it has no base runs, and the run fails

### Requirement: The judge is a stronger model than the one under test

`scripts/skill-test.sh run` SHALL have Sonnet answer each `judge:` question, whatever model runs the case.

#### Scenario: A judge question on a Haiku run

- GIVEN a behavior case with a `judge:` grader
- WHEN `scripts/skill-test.sh run` runs it on Haiku
- THEN Sonnet answers the question for each run

## MODIFIED Requirements

### Requirement: Trigger and skip cases

Every skill in `skills/` and `.agents/skills/` SHALL have a trigger case, a request it should fire on, and a skip case, a request where it would most likely fire by mistake, in `evals/<skill>.md`. `scripts/skill-test.sh check` MUST fail for a changed skill whose file lacks either, unless only the user can invoke the skill and no index lists it.

#### Scenario: Trigger cases run

- WHEN `scripts/skill-test.sh run --kind trigger` or `--kind skip` runs
- THEN a trigger case passes when the skill fires in at least 2 of 3 runs
- AND a skip case passes when it fires in at most 1 of 3
- AND a case that does neither runs again, as "A failed case runs again" says

#### Scenario: A changed skill without a skip case

- GIVEN a commit that changes a skill whose `evals/<skill>.md` has a trigger case and no skip case
- WHEN `scripts/skill-test.sh check` runs
- THEN it fails

### Requirement: Persistent behavior tests

Each tested skill SHALL have one file `evals/<skill>.md` with `## trigger`, `## skip` and `## behavior: <slug>` sections, a behavior section followed by `### Passes when` and the one-line graders of a change test. Its cases MUST NOT be deleted while the skill exists. `scripts/skill-test.sh run` SHALL run them on any model and effort, given with `--model` and `--effort`, 3 times each, and a case passes at 2. A failing persistent case MUST NOT block a commit.

#### Scenario: A run on a new model

- WHEN `scripts/skill-test.sh run --model <model> --effort <effort>` runs
- THEN each persistent case runs 3 times on that model
- AND a trigger or behavior case passes when 2 runs pass, and a skip case when the skill stays unloaded in 2 runs
- AND a case under 2 runs again, as "A failed case runs again" says
- AND the results go to the log, and no check reads them

#### Scenario: Settings for every behavior case

- GIVEN `evals/<skill>.md` with a frontmatter at its top that sets `max_turns`, `tools` or `disallowed_tools`
- WHEN its behavior cases run
- THEN each runs with those settings

### Requirement: One log per layer

Every run of either kind SHALL add one line per case to the layer's committed `evals.jsonl`, at its root, with the date, kind, skill, case, model, effort, passes, runs, cost and a hash of the skill's folder and the test file. The date MUST be the UTC time of the run, such as `2026-12-13T04:22:31Z`. Readers MUST accept older lines that hold only the day. A line of a case that ran at the merge base too SHALL also hold that run's passes, runs and commit, in `base`. A change test's case is its timestamp. Each run MUST leave the lines sorted by skill, then by date.

#### Scenario: Two checkouts run tests

- GIVEN two branches that each ran tests of different skills
- WHEN one merges the other, even with merge drivers ignored, as GitHub does
- THEN Git keeps both sets of lines without a conflict

#### Scenario: Two runs on one day

- GIVEN two lines for the same case on the same day, at different times
- WHEN `scripts/skill-test.sh check` or `matrix` picks the latest
- THEN it picks the later time, and a date-only line counts as earlier than any time of its day

#### Scenario: Lines keep their bytes

- GIVEN a log with lines in any order
- WHEN a run sorts it
- THEN every line it held is still there, byte for byte, and only the order changed

### Requirement: Skill-test runs in pull request comments

A pull request body SHALL carry no skill-test results. The author SHALL post the runs that the branch adds to `evals.jsonl` as a pull request comment that MUST start with `<!-- skill-test -->`, and after a rerun SHALL post a new one with only the cases run since their last comment, never editing an earlier one. `scripts/skill-test.sh comment <PR>` SHALL build it from the pull request's base and head and post it, with `--print` only print it, and with `--from-base` show every case the branch adds, whatever earlier comments showed. No CI check SHALL read skill-test results.

#### Scenario: A pull request changes a skill

- GIVEN a branch whose change test ran and whose `evals.jsonl` lines are committed and pushed
- WHEN its author opens the pull request
- THEN its body follows the template with no test results
- AND the author runs `scripts/skill-test.sh comment <PR>`, which posts a comment that starts with `<!-- skill-test -->` and lists the runs the branch adds, by case

#### Scenario: What the comment shows

- GIVEN a branch whose `evals.jsonl` lines hold change tests and persistent runs, and no skill-test comment of its author yet
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN it counts only the latest run of each case, and shows no detail of single runs
- AND its second line is `<!-- head: SHA -->`, with the head it shows
- AND its headline is `## 🧪 Skill tests: ✅ pass`, or `## 🧪 Skill tests: ❌ fail` when any row is ❌
- AND its table has the columns status, skill, case, kind, result, needed and before, where needed is 2/3 of the runs, rounded up
- AND it has a row for each change test, whose case is its `# title` and whose kind is `fix` when the branch has a run of it at the base and `feature` otherwise, with that base run as before for a fix
- AND it has a row for each persistent case new to the branch, and for each persistent case that is not ✅, with before the base runs of its line, or, when the line has none, the latest run of the same case, model and effort on the default branch at the merge base
- AND a row is ✅ when it passes, ⚠️ when it passes but fails more than one run beyond what before's rate predicts, that is when (runs − passes) − (before's runs − before's passes) × runs / before's runs > 1, so that 2/3 and 4/5 against 3/3 are ✅, ❌ when it falls under needed or is a fix that does not beat its base, and ➖ when it is a persistent case that falls under needed and does no worse than the base runs of its line by more than chance, or, when the line has none, that fails on the default branch too
- AND a last line gives the model, effort and day, the count of the other persistent cases, which passed as on the default branch, and what ➖ means when a row has it

#### Scenario: The author reruns a test

- GIVEN a pull request with a skill-test comment of its author, whose `<!-- head: SHA -->` line names a head that the current head contains
- WHEN the author pushes new `evals.jsonl` lines and runs `scripts/skill-test.sh comment <PR>` again
- THEN the script posts a new comment, and the earlier one stays as it was
- AND the new comment has a row only for each case with a line that the named head lacks
- AND each row counts the case's latest run, and a fix's latest base run, of all the lines the branch adds
- AND a skill-test comment of anyone else changes nothing, so that no one can hide a run

#### Scenario: Nothing ran since the last comment

- GIVEN a pull request whose head adds no `evals.jsonl` line since the head named in its author's last skill-test comment
- WHEN the author runs `scripts/skill-test.sh comment <PR>`, with or without `--print`
- THEN the script stops with an error and posts nothing

#### Scenario: The branch lost the head of the last comment

- GIVEN a pull request whose author's last skill-test comment names a head that the current head does not contain, such as after a force-push
- WHEN the author runs `scripts/skill-test.sh comment <PR>`
- THEN the comment shows every case the branch adds, as the first comment does

#### Scenario: A case the head no longer has

- GIVEN a branch that ran a persistent case and then removed its section from `evals/<skill>.md`, while the file stays
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN the comment has no row for that case, and its runs count toward neither the headline nor the other persistent cases

#### Scenario: Reposting every case since the merge base

- GIVEN a pull request whose author's last skill-test comment names its current head
- WHEN the author runs `scripts/skill-test.sh comment <PR> --from-base`
- THEN the comment shows every case the branch adds, as the first comment does, and the earlier comments stay as they were

#### Scenario: Checking the comment before posting it

- WHEN the author runs `scripts/skill-test.sh comment <PR> --print`
- THEN the script prints the comment and posts nothing

#### Scenario: CI runs on the pull request

- GIVEN a pull request with or without a `<!-- skill-test -->` comment
- WHEN its checks run
- THEN no check reads the comment or `evals.jsonl`

### Requirement: A persistent miss gets one decision

A persistent trigger or skip case that passes under 8 of its 12 runs on Haiku at low effort SHALL also run 5 times on a stronger model or at a higher effort. It SHALL then get one decision, fix the skill, change the test or accept the miss, recorded with its runs in the `design.md` of an OpenSpec change. A test MUST change only to remove a cause that is not the skill's, never only to make the skill load more often.

#### Scenario: A stronger model fixes the miss

- GIVEN a trigger case that passes 5 of 12 runs on Haiku at low effort and 5 of 5 on Sonnet at low effort
- WHEN the agent settles it
- THEN the decision records both rates
- AND the case is accepted, unless a small fix to the skill's description is clear

#### Scenario: Every model misses

- GIVEN a skip case that every model fails
- WHEN the agent reads the traces
- THEN the decision names what the models read and why
- AND the test changes only when its prompt is not on the skip side

### Requirement: Reads through Bash count

`reads: <regex>` and the generated `loaded` grader MUST match a Bash command that names a matching file, such as `cat`, as well as a Read of it. The `loaded` grader MUST also match a command that prints the skill's `SKILL.md` without naming the file, such as a loop over skill names. In a behavior case it MUST also match a read of a file in the skill's `references/`, because another skill can send the agent straight to one.

#### Scenario: An agent reads a reference with cat

- GIVEN a case with `reads: know-your-audience/references/pull-requests\.md`
- WHEN the agent runs `cat` on that file and never uses Read
- THEN the grader passes

#### Scenario: An agent reads several skills in a loop

- GIVEN a case that expects `pre-commit-checks` to load
- WHEN the agent runs `for s in pre-commit-checks know-your-audience; do cat "$s/SKILL.md"; done`
- THEN the `loaded` grader passes

#### Scenario: Another skill sends the agent to a reference

- GIVEN a behavior case of `harnesses`, and a skill that names one of its references by path
- WHEN the agent reads that reference and never reads `harnesses/SKILL.md`
- THEN the `loaded` grader passes
- AND in a trigger case the same reads fail it
