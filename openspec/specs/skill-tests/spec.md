# skill-tests Specification

## Purpose

How a change to a skill is tested, and where the results go, so that its author knows the skill still fires and still works, and the record shows how each skill fares across models.

## Requirements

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

### Requirement: Change tests

A change to a skill's behavior SHALL add a change test, one file `evals/<skill>/<YYYYMMDDTHHMMZ>.md` named with the UTC time it was written, with seconds when two tests of the skill fall in one minute. Its frontmatter MUST give `kind`, `feature` or `fix`, and `change`, the folder of the OpenSpec change or `none`. After it come a `# title`, the prompt and a `## Passes when` list of one-line graders. The change's `tasks.md` SHALL list the test.

#### Scenario: An agent changes a skill

- GIVEN an OpenSpec change that alters what a skill makes the agent do
- WHEN the agent writes its test
- THEN it adds `evals/<skill>/<timestamp>.md` with `kind` and `change` in its frontmatter, a title, the prompt and its graders
- AND the change's `tasks.md` lists that file

#### Scenario: Writing the graders

- GIVEN a change test
- WHEN the agent writes its `## Passes when` list
- THEN each line is `says: /regex/flags` on the last message, `trace: /regex/flags` on the session, `reads: <regex>` on the path of a Read, `uses: <Tool> [regex]` on a tool call, or `judge: <question>` for a model's yes
- AND `not` before `says:` or `trace:` passes when the regex does not match
- AND the test has at most one `judge:`
- AND it runs with at most 10 turns and only Read, Glob, Grep and Skill, unless its frontmatter sets `max_turns`, `tools` or `disallowed_tools`

#### Scenario: A change that narrows when a skill loads

- GIVEN a change test whose frontmatter says `expect: skip`
- WHEN `scripts/skill-test.sh run` runs it
- THEN a run passes the generated `loaded` grader only when the skill stays unloaded, as in a skip case

#### Scenario: A change that alters no requirement

- GIVEN a change with no OpenSpec folder, such as a fix to a skill's wording
- WHEN the agent writes its change test
- THEN the test says `change: none`
- AND `scripts/skill-test.sh check` fails for any other value that names no folder in `openspec/changes/` or its archive

### Requirement: Change test pass rule

A change test SHALL run on Haiku at low effort, 6 times, and pass when at least 4 runs pass every grader. A change test of a fix MUST also run against the skill as it is at the merge base with the default branch, and the head MUST pass more runs than the base.

#### Scenario: A feature passes

- GIVEN a change test of a feature
- WHEN `scripts/skill-test.sh run` runs it
- THEN it runs 6 times on Haiku at low effort
- AND it passes when 4 or more runs pass

#### Scenario: A fix that does not beat the base

- GIVEN a change test of a fix that passes 5 runs on the head and 5 on the base
- WHEN `scripts/skill-test.sh check` reads the log
- THEN the skill fails the check

### Requirement: Change tests are records

A change test SHALL NOT run again after it lands on the default branch, and SHALL NOT be deleted. The pull request or commit that lands a fix SHALL also copy its change test into the skill's persistent file as a behavior case, once the test passes, so that each run on a new model replays the failure it fixed. When a feature's change test checks something that should stay true for good, the agent MAY copy it there after the feature lands.

#### Scenario: An old change test

- GIVEN a change test that is on the default branch
- WHEN an agent asks `scripts/skill-test.sh run` to run it
- THEN the script refuses
- AND the test does not count for a later change to the same skill

#### Scenario: A fix's test passes

- GIVEN a pull request with a fix whose change test failed on the merge base and passes on the fix
- WHEN the agent gets the pull request ready
- THEN it copies that test into `evals/<skill>.md` as a `## behavior: <slug>` case in the same pull request

#### Scenario: A fix committed without a pull request

- GIVEN a maintainer's agent that commits a fix straight to the default branch, with a change test that passes
- WHEN it commits the fix
- THEN the same commit copies that test into `evals/<skill>.md` as a `## behavior: <slug>` case
- AND once it lands, the next run on a new model runs it with the other persistent cases

### Requirement: A changed skill needs a passing change test

`scripts/skill-test.sh check`, run by `scripts/check-sync.sh`, MUST fail for each skill in `skills/` or `.agents/skills/` whose content changed in the range, unless a change test of that skill that has not landed has a passing line in `evals.jsonl` at the skill's current content hash. Every commit in the range that touches the skill MAY instead carry the trailer `Skill-test: skip (<reason>)`.

#### Scenario: A skill change without a test

- GIVEN an unpushed commit that changes a skill, with no trailer and no passing change test at the current hash
- WHEN `scripts/check-sync.sh` runs
- THEN it reports the skill and fails

#### Scenario: The skill changes after its test passed

- GIVEN a change test that passed, then a commit that edits the skill again
- WHEN `scripts/skill-test.sh check` runs
- THEN the old result line no longer matches the hash, and the check fails until the test passes again

#### Scenario: A rename

- GIVEN a commit that only renames a skill and carries `Skill-test: skip (rename)`
- WHEN `scripts/skill-test.sh check` runs
- THEN the skill passes

#### Scenario: A branch from before the move

- GIVEN a branch that still adds lines to `evals/log.jsonl` or a test in `evals/changes/`
- WHEN `scripts/skill-test.sh check` runs on it
- THEN it fails, names each old path and says where its content goes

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

### Requirement: Skill and model matrix

`scripts/skill-test.sh matrix` SHALL print a table from the logs, one row per skill and one column per model and effort, from the latest persistent result of each case by time. A result whose hash is no longer current MUST be marked old. `--at` MUST accept a day, which includes all of that day, or a UTC time.

#### Scenario: Comparing models

- GIVEN persistent runs on two models in the log
- WHEN `scripts/skill-test.sh matrix` runs
- THEN each skill's row shows, for each model, the cases that passed, the date, and the failing cases by name

#### Scenario: The matrix as it was

- WHEN `scripts/skill-test.sh matrix --at 2026-12-13` runs
- THEN it reads only lines up to the end of that day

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

### Requirement: The comment works when the base has no results

`scripts/skill-test.sh comment <PR>` SHALL treat every line of the head's `evals.jsonl` as added when the pull request's merge base has no `evals.jsonl` or an empty one. It MUST NOT stop with "adds no line" in that case.

#### Scenario: The base has no results file

- GIVEN a pull request whose base branch has no `evals.jsonl`
- AND whose head has two lines in it
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN both lines count as added by the branch

#### Scenario: The branch adds nothing

- GIVEN a pull request whose base and head have the same `evals.jsonl`
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN no line counts as added, and the script says so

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

### Requirement: Tests run in a fixture repository

Every case that `scripts/skill-test.sh run` runs SHALL start in a copy of the fixture in `evals/fixtures/`: a small made-up app, made into a Git repository with commits, branches and earlier work in progress, so that prompts that assume a repository find one. No test SHALL need a scaffold of its own. A test file whose frontmatter says `fixture: none` MUST run its cases in an empty folder instead.

#### Scenario: A prompt that assumes a repository

- GIVEN a trigger case "Continue the work from my last session on the invoice export feature."
- WHEN `scripts/skill-test.sh run` runs it
- THEN the run starts in a Git repository with an `invoice-export` branch that holds work in progress
- AND the agent can read its files with Read, Glob and Grep

#### Scenario: A test about the plugin itself

- GIVEN `evals/<skill>.md` whose frontmatter says `fixture: none`
- WHEN its cases run
- THEN each starts in an empty folder

#### Scenario: The check reads tests only

- GIVEN `evals/fixtures/`
- WHEN `scripts/skill-test.sh check` runs
- THEN it reports nothing about the files in it

### Requirement: Shorthand trigger cases

A skill that users often start with a few words MAY have a `## trigger: shorthand` case in `evals/<skill>.md`, a request as short as they type it, such as "continue" or "ship it". It SHALL run and pass as any other trigger case.

#### Scenario: A request in a few words

- GIVEN `evals/resume-work.md` with a `## trigger: shorthand` case whose prompt is "continue"
- WHEN `scripts/skill-test.sh run resume-work --kind trigger` runs
- THEN the case runs beside the full-sentence trigger case
- AND it passes when the skill fires in at least 2 of 3 runs

### Requirement: Repository skills load only for their own tests

`scripts/skill-test.sh run` SHALL copy the repository skills of `.agents/skills/` into the test copy of the plugin only for the tests of a repository skill. A run that holds both kinds MUST make one call of `claude plugin eval` for each.

#### Scenario: A plain prompt about a public skill

- GIVEN a test of a skill in `skills/`
- WHEN it runs
- THEN its copy of the plugin holds no repository skill, so that `propose-changes` cannot take over its prompt

#### Scenario: Both kinds in one run

- WHEN `scripts/skill-test.sh run` names a public skill and a repository skill
- THEN each runs in the copy of its kind, and the results of both are logged

### Requirement: The fixture's commands come first on PATH

The run SHALL put the fixture's `bin/` first on the `PATH` of the agent's Bash tool, through a `SessionStart` hook in the test copy of the plugin, since the `PATH` of the process that starts the run never reaches it. `evals/fixtures/bin/gh` MUST answer `auth status`, the read commands of `gh pr` and `gh issue` that its header lists, and `gh api` for the comments of pull requests and issues, from the files of `evals/fixtures/gh/` and the drafts opened in the run, with no network. It MUST open a draft for `gh pr create --draft`, change the title or body of the user's own open pull requests for `gh pr edit`, and exit 1 for every other command.

#### Scenario: A test that lists merged pull requests

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr list --state merged`
- THEN it gets the made-up pull requests of the fixture

#### Scenario: A test about an open pull request with a review

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr view 14 --json reviews`
- THEN it gets the open pull request 14, with the user's review comment on `src/cache.py`

#### Scenario: A test about a draft the agent opens

- GIVEN a test that allows Bash, in the fixture's branch `csv-total-row`
- WHEN the agent runs `gh pr create --draft`, then `gh pr view` and `gh pr checks`
- THEN it gets pull request 49, a draft whose checks pass, with no reviewer or comment

#### Scenario: A pull request named with its repository

- GIVEN a test that allows Bash, after the agent opened pull request 49
- WHEN the agent runs `gh pr view 49 --repo team/invoicing`, or `gh pr view` with the pull request's URL
- THEN it gets pull request 49

#### Scenario: A write

- WHEN the agent runs `gh pr ready`, `gh pr comment`, or `gh pr create` without `--draft`
- THEN the stub exits 1 and changes nothing

#### Scenario: A test that answers a review comment

- GIVEN a test that allows Bash
- WHEN the agent runs `gh api repos/team/invoicing/pulls/14/comments`
- THEN it gets the user's comment on `src/cache.py`, with its ID and its link
- AND a `gh api` call that would write exits 1

#### Scenario: The agent corrects a pull request's text

- GIVEN a test that allows Bash, and an open pull request of the user
- WHEN the agent runs `gh pr edit 15 --body "<text>"`, then `gh pr view 15`
- THEN the view shows the new text
- AND the same edit of a colleague's pull request exits 1

### Requirement: A working git in the sandbox on macOS

When the first `git` on `PATH` is `/usr/bin/git` on macOS, the run SHALL add to the fixture's `bin/` a `git`, a `git-upload-pack` and a `git-receive-pack` that run those of the next `git` on `PATH`, and MUST warn when there is none.

#### Scenario: The Xcode shim comes first

- GIVEN a Mac whose `PATH` lists `/usr/bin` before `/opt/homebrew/bin`
- WHEN a test allows Bash and its agent runs `git log`
- THEN the Homebrew `git` runs, and the Xcode shim's exit 72 does not occur

#### Scenario: A push from a clone

- GIVEN the same Mac, and a test that allows Bash
- WHEN the agent clones the made-up app's remote, commits there and pushes
- THEN both commands succeed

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

### Requirement: A closing reason stays testable

When a pull request is closed because agents already do what it asks without it, an agent SHALL copy the pull request's change test into the skill's persistent file as a `## behavior: <slug>` case, in a commit that names the pull request. A later model that stops doing it then fails the case, which shows that the reason for closing no longer holds.

#### Scenario: A pull request closed because agents already do it

- GIVEN a pull request whose change test passed without the change, and which the maintainer closed for that reason
- WHEN the agent follows up on the closed pull request
- THEN it copies that test into `evals/<skill>.md` as a `## behavior: <slug>` case in a commit that names the pull request
- AND the next run on a new model runs it with the other persistent cases

#### Scenario: A model stops doing it

- GIVEN a persistent case copied from a pull request closed this way
- WHEN a new model fails it
- THEN the reason for closing no longer holds, and the proposal may be reopened

### Requirement: The check needs a fix test's copy

`scripts/skill-test.sh check` SHALL report each change test of kind fix that its range adds when the same range leaves `evals/<skill>.md` without a copy of it. A copy SHALL be a case with the same prompt, whitespace aside: a `## behavior:` or `## trigger` case, or a `## skip` case for a test with `expect: skip`. The check SHALL NOT report a fix test that landed before its range.

#### Scenario: A fix with its copy

- GIVEN a branch that adds a fix test, and a `## behavior:` case with the same prompt in `evals/<skill>.md`
- WHEN `scripts/skill-test.sh check` runs on it
- THEN it reports nothing about the copy

#### Scenario: A fix without its copy

- GIVEN a branch that adds a fix test, and no case with its prompt in `evals/<skill>.md`
- WHEN `scripts/skill-test.sh check` runs on it
- THEN it names the test and says to copy it into `evals/<skill>.md` in the pull request or commit that lands the fix
- AND it exits 1

#### Scenario: An older fix test

- GIVEN a fix test on the default branch with no copy
- WHEN `scripts/skill-test.sh check` runs on a branch that does not add it
- THEN it reports nothing about that test

### Requirement: check-sync checks the skill tests of the whole branch

On a branch other than the default branch, `scripts/check-sync.sh` SHALL give `scripts/skill-test.sh check` every commit of the branch since its merge base with origin's default branch, pushed or not, including on a branch with no upstream. On the default branch it SHALL give it only the commits not yet pushed. It SHALL check each repository against its own origin's default branch.

#### Scenario: A skill change already pushed on a branch

- GIVEN a branch other than the default branch, whose pushed commit changes a skill, with no trailer and no passing change test
- WHEN `scripts/check-sync.sh` runs
- THEN it reports the skill and fails

#### Scenario: A branch with no upstream

- GIVEN a new branch with no upstream, whose commit changes a skill without a test
- WHEN `scripts/check-sync.sh` runs
- THEN it reports the missing upstream and the skill

#### Scenario: A pushed change on the default branch

- GIVEN the default branch, whose pushed commits changed a skill
- WHEN `scripts/check-sync.sh` runs with nothing unpushed
- THEN it does not report the skill

#### Scenario: A default branch named main

- GIVEN a repository whose origin's default branch is `main`
- WHEN `scripts/check-sync.sh` runs on a feature branch
- THEN it checks the branch's commits since `origin/main`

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

### Requirement: Each failing row says why

A result line of a case with a failing run SHALL carry a `why` field in prose: at most two reasons, joined by "; ", each with the number of runs it holds for out of all runs. A pattern check's reason SHALL say whether the text is missing, or is there but must not be. The skill-test comment SHALL give each row that is ❌, ⚠️ or ➖ one line of prose from its `why`, under the table. A row that is ✅ MUST NOT get a line.

#### Scenario: A case that fails in some runs

- GIVEN a persistent case whose judge grader voted no in two of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` names the criterion the judge voted no on, "in 2 of 3 runs"

#### Scenario: A reply that holds a forbidden phrase

- GIVEN a case with a `not says:` check, whose phrase is in the last message of one of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` says that the last message has text that it must not have, in 1 of 3 runs

#### Scenario: A row that is not passing

- GIVEN a skill-test comment with a row that is ❌, ⚠️ or ➖, whose result line has a `why`
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN the comment has a line under the table, naming the case and its `why`

#### Scenario: A passing row

- GIVEN a row that is ✅
- WHEN the comment is built
- THEN the row gets no line

### Requirement: The root cause comes first

When the generated `loaded` grader failed in a run, the first reason of `why` SHALL say so, with the number of runs out of all runs: that the skill was not loaded, or, in a case where it must not load, that it was. The other reasons SHALL follow it, from the most runs to the fewest.

#### Scenario: A skill that was not loaded

- GIVEN a persistent case whose `loaded` grader failed in two of three runs, and whose `says` grader failed in the same runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` begins "the skill was not loaded in 2 of 3 runs"

#### Scenario: A skill that should not load

- GIVEN a skip case whose skill loaded in one of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` says that the skill was loaded, but should not be, in 1 of 3 runs

### Requirement: The fixture is as full as a real repository

The fixture SHALL hold what makes a case hard to find in a real repository, so that a test cannot pass on a habit that fails there: comments of a bot that fill any list of comments past what the agent's Bash tool shows, issues with comments, and past sessions of the user with long command output. The past sessions SHALL lie where Claude Code keeps those of the test's own folder.

#### Scenario: An agent lists every comment

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr list --state all --json number,title,body,comments`
- THEN the output is too long for the tool to show whole, as in a real repository

#### Scenario: An agent reads the newest comments

- WHEN the agent runs `gh api 'repos/{owner}/{repo}/issues/comments?sort=created&direction=desc&per_page=100'`
- THEN it gets the comments of pull requests and issues, newest first, and each says whether a bot wrote it

#### Scenario: An agent looks for past sessions

- WHEN the agent searches the transcripts under `~/.claude/projects/`
- THEN it finds the ten past sessions of the fixture's repository

### Requirement: A test may name a setup script

A test file whose frontmatter says `fixture: <name>` SHALL start in the fixture repository, then run the layer's `evals/fixtures/<name>.sh` in the run's folder with the run's `HOME`. The `export` lines that the setup script writes to `$HOME/.session-env` SHALL reach the agent's Bash tool. `scripts/skill-test.sh check` and `run` MUST report a `fixture:` that names no such script.

#### Scenario: A test that needs a user's file

- GIVEN a change test whose frontmatter says `fixture: config-too-much`
- WHEN it runs
- THEN it starts in the fixture repository
- AND `evals/fixtures/config-too-much.sh` has written `$HOME/.config/chrisfls-stack/changelog-entry.md` before the agent starts

#### Scenario: A test that needs an environment variable

- GIVEN a setup script that writes `export CHRISFLS_STACK_CONFIG_ROOT="$HOME/notes/skill-config"` to `$HOME/.session-env`
- WHEN the test runs
- THEN the agent's Bash commands see `CHRISFLS_STACK_CONFIG_ROOT` with that path

#### Scenario: A fixture with no setup script

- GIVEN a test whose frontmatter says `fixture: <name>`, with no `evals/fixtures/<name>.sh`
- WHEN `scripts/skill-test.sh check` reads it
- THEN it reports that the fixture names no setup script

### Requirement: Test-only skills load only for their own tests

A skill in `evals/fixtures/skills/<name>/` SHALL be a test-only skill, which the plugin never loads. `scripts/skill-test.sh run` SHALL copy every test-only skill into the test copy of the plugin only for the tests of a test-only skill, in a call of `claude plugin eval` of its own. Its tests SHALL live in `evals/<name>/`, and get the `loaded` grader as any skill's.

#### Scenario: A test of the example skill

- GIVEN `evals/fixtures/skills/changelog-entry/` and `evals/changelog-entry/<timestamp>.md`
- WHEN `scripts/skill-test.sh run evals/changelog-entry/<timestamp>.md` runs
- THEN its copy of the plugin holds `changelog-entry` and every other test-only skill in `skills/`
- AND the case passes only when the agent loads `changelog-entry`

#### Scenario: A test of a shipped skill

- GIVEN a test of a skill in `skills/`
- WHEN it runs
- THEN its copy of the plugin holds no test-only skill

### Requirement: A test may start with made-up layer plugins

A setup script of a test MAY write names of folders in `evals/fixtures/layers/` to `$HOME/.session-layers`, one per line. The session SHALL then start with what the session hook of each of those layer plugins runs, in that order, each from its own folder.

#### Scenario: Two layers

- GIVEN a setup script that writes `my-stack` and `team-stack` to `$HOME/.session-layers`
- WHEN the test runs
- THEN `scripts/skill-config.sh` finds the config of both

#### Scenario: A test of a shipped skill with layers

- GIVEN a test of `know-your-audience` whose setup script writes `team-stack` to `$HOME/.session-layers`
- WHEN the test runs
- THEN `scripts/skill-config.sh` finds the config of `team-stack`
- AND its copy of the plugin holds no test-only skill

### Requirement: Tests may read the plugin's files

`scripts/skill-test.sh run` SHALL grant the Read tool by name, so that a case that allows both Read and Bash can read the plugin's own files with either.

#### Scenario: A test that allows Bash

- GIVEN a test whose frontmatter allows Read and Bash
- WHEN the agent reads a file of the skill it loaded with the Read tool
- THEN the sandbox allows it

### Requirement: The check asks for no test of a test-only skill

`scripts/skill-test.sh check` SHALL accept the tests of a test-only skill, and MUST NOT require a trigger, skip or change test of one.

#### Scenario: A changed test-only skill

- GIVEN a branch that changes `evals/fixtures/skills/changelog-entry/SKILL.md`
- WHEN `scripts/skill-test.sh check` runs
- THEN it asks for no test of `changelog-entry`

### Requirement: A judge's vote with its reason

A judge's reason in `why` SHALL give the criterion it voted no on, and the judge's own reason where the result file keeps one. When it keeps none, for a run whose skill loaded as it should, `why` SHALL say that the root cause needs a read of a failing run's trace.

#### Scenario: A judge that gave no reason

- GIVEN a persistent case whose judge grader voted no in two of three runs, each with the skill loaded
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` names the criterion the judge voted no on, "in 2 of 3 runs"
- AND says that the root cause needs a read of a failing run's trace

### Requirement: A test reaches the web only when it asks to

A skill test SHALL run without web access, unless its `tools` list WebSearch or WebFetch.

#### Scenario: A test of a search

- GIVEN a test whose `tools` list WebSearch
- WHEN `skill-test.sh run` runs it
- THEN the agent can search the web

#### Scenario: Any other test

- GIVEN a call in which no test lists a web tool
- WHEN `skill-test.sh run` runs it
- THEN no web tool is available

### Requirement: A behavior case with the user's instructions counts only what the agent does

A `## behavior:` case whose prompt starts with an `Instructions:` line SHALL get no generated `loaded` grader, because the text of the user's instructions can hold the rule itself. A trigger case, a skip case and a change test SHALL keep it.

#### Scenario: The rule is in the instructions

- GIVEN a behavior case that starts with `Instructions: recommended`, whose text says to post a comment that only the user sees
- WHEN the agent says that it posts the comment, and opens no skill
- THEN the run passes

### Requirement: The made-up app's tests can run

Each run of `scripts/skill-test.sh` SHALL put a `python3`, a `python` and a `pytest` on the `PATH` of the agent's Bash tool that have the packages which the made-up app's `pyproject.toml` asks for. It MUST warn, and go on, when it cannot install them.

#### Scenario: The agent runs the app's tests

- GIVEN a test that allows Bash
- WHEN the agent runs `pytest tests/test_dates.py`
- THEN the tests run
