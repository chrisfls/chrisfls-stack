# change-proposals Specification

## Purpose

How a change to the repository is proposed, recorded and described, so that a reviewer can see what it alters and whether to merge it.

## Requirements

### Requirement: Specs record what the repository provides

The repository SHALL keep specs of what it provides in `openspec/specs/<capability>/spec.md`, in OpenSpec's format.

#### Scenario: A change alters behavior

- GIVEN a change that adds, changes or removes a requirement
- WHEN it is proposed
- THEN it has a folder in `openspec/changes/<name>/` with a proposal, tasks and a delta for each capability it touches

#### Scenario: A change alters no behavior

- GIVEN a change that alters no requirement, such as a typo fix
- WHEN its pull request is opened
- THEN it needs no change folder, and the pull request says why

### Requirement: Nothing needs the OpenSpec CLI

Specs and changes SHALL be writable and readable without OpenSpec's CLI, from Claude Code or Amp.

#### Scenario: Node is missing

- GIVEN a machine without Node 22.20 or later
- WHEN an agent proposes a change
- THEN it writes the change folder by hand, and no check fails for lack of the CLI

### Requirement: One change per repository

A change that also needs a layer plugin that vendors this plugin SHALL have one change folder in each repository, with the same name. The layer plugin's proposal links this repository's change and pull request, and this repository never names the layer plugin.

#### Scenario: A change spans this plugin and a layer plugin

- WHEN the change is proposed
- THEN this repository's change is proposed first
- AND the layer plugin's proposal links it

### Requirement: Archive after merge

A change SHALL be archived on `master` after its pull request merges, which moves it to `openspec/changes/archive/` and merges its deltas into the specs.

#### Scenario: A merged change is still open

- GIVEN a change in `openspec/changes/` whose pull request has merged
- WHEN an agent proposes a new change
- THEN it archives the merged one first

### Requirement: Pull request template

Each pull request body SHALL follow `.github/pull_request_template.md`, which has four sections: a TL;DR of one sentence with a table that pairs each problem with its solution; Pending decisions; a Merging it list of pros, costs and steps after merging, and how to undo the change; and a How section for whoever reads the diff, which links the change it implements. The template SHALL ask to say each fact once, in bullets with nested bullets for detail.

#### Scenario: A reader skims the body

- WHEN someone reads only the TL;DR, its table, Pending decisions and Merging it
- THEN they know what the pull request changes, why, what waits on them, what merging it costs, and how to undo it

#### Scenario: A section does not apply

- GIVEN a change with no pending decision, no known cost or risk, or nothing checked by hand
- WHEN its author fills in the template
- THEN Pending decisions says "None", the ⚠️ bullet says "None known" or the 🧪 line is deleted, and every section stays

### Requirement: Skill-test results stay out of the body

The template SHALL NOT ask for skill-test results. They stay in the repository's results log, as the `skill-tests` spec says, and never in the pull request body. The template's optional 🧪 line SHALL hold only checks done by hand.

#### Scenario: A pull request changes a skill

- WHEN its author fills in the template
- THEN the body has no test results, and the 🧪 line, if kept, names only what was checked by hand

### Requirement: Publish the wiki after merge

After a pull request that changed `docs/` merges, the maintainer or an agent SHALL run `scripts/publish-wiki.sh` from the default branch. The `propose-changes` repository skill MUST say so beside the archive step, and say what a page's covers line and the trailer `Docs: unchanged (<reason>)` are.

#### Scenario: A pull request that changed a page has merged

- GIVEN a merged pull request that changed a page of `docs/`
- WHEN an agent is asked what is left to do
- THEN it runs `scripts/publish-wiki.sh`, after it archives the change

#### Scenario: A commit changes a covered path but not its page

- GIVEN a commit that changes a path some page covers, and the page needs no change
- WHEN `check-sync.sh` fails for it
- THEN the agent gives the commit the trailer `Docs: unchanged (<reason>)`, or updates the page

### Requirement: Draft until tested

A pull request SHALL open as a draft once its change has a first commit, and each commit SHALL be pushed as soon as it is made. It SHALL be marked ready as soon as its tests have run, with each failure fixed or posted as a decision, even while decisions are pending, because the maintainer reviews only pull requests marked ready. It SHALL be marked draft again as soon as a change needs a test rerun or a page update.

#### Scenario: The first commit of a change

- GIVEN a change with its first commit
- WHEN the author pushes it
- THEN the author opens its pull request as a draft

#### Scenario: Decisions made and tests run

- GIVEN a draft pull request whose decisions the maintainer made in comments
- WHEN the author has applied them, and the tests have run and pass
- THEN the author marks it ready

#### Scenario: Tests run with a decision pending

- GIVEN a draft pull request that lists a pending decision
- WHEN its tests have run and pass
- THEN the author marks it ready, and the decision stays listed for the maintainer

#### Scenario: A change needs a new decision

- GIVEN a pull request marked ready
- WHEN a change raises a new decision
- THEN the author lists it under Pending decisions, and the pull request stays ready

#### Scenario: A change needs a test rerun

- GIVEN a pull request marked ready
- WHEN a change needs a test rerun or a page update
- THEN the author marks it draft again until that is done

### Requirement: Open decisions go to the maintainer

The author SHALL list under Pending decisions in the pull request body each choice that waits on the maintainer, with its options and what each changes, and link the lines it needs read in the diff. It MUST NOT list a request to approve the change, which the review does. Meanwhile the author SHALL go on with the option it recommends. The maintainer decides in a comment, and the author then applies the decision and removes it from the list.

#### Scenario: The author is unsure between two ways

- GIVEN a change that can be done in two ways
- WHEN the author cannot tell which the maintainer wants
- THEN the author goes on with the one it recommends, and lists both under Pending decisions, with a link to the lines they concern
- AND the pull request is marked ready once its tests have run

#### Scenario: The maintainer wants to approve the text

- GIVEN a change whose author is sure of each choice, and a maintainer who asked to approve its text
- WHEN the author fills in the body
- THEN Pending decisions says "None", and the maintainer approves the text by reviewing the pull request

#### Scenario: The maintainer decides

- GIVEN a decision listed under Pending decisions
- WHEN the maintainer decides it in a comment
- THEN the author applies the decision and removes it from the list

### Requirement: Tests and pages only when needed

A test SHALL run once no pending decision could change what it tests, and rerun only after a change to what it tests. A page that compares options, such as a Claude artifact, MAY be linked for distinctions hard to tell apart in text, and SHALL be updated only when a change alters what it shows.

#### Scenario: A decision the test does not depend on

- GIVEN a pending decision about a script
- WHEN the change test of a skill that the decision cannot change is ready
- THEN the author runs that test without waiting for the decision

#### Scenario: A change the page does not show

- GIVEN a pull request that links a comparison page
- WHEN a change alters nothing the page shows
- THEN the page stays as it is

### Requirement: Plain-sentence subjects and titles

Each commit subject and pull request title SHALL be a plain sentence, such as "Add a budget for the idle context", and SHALL NOT start with a Conventional Commits type and scope, such as "feat(budget): ". `scripts/check-sync.sh` SHALL fail on each unpushed commit whose subject does, and, with `--fetch`, on the current branch's open pull request when its title does. It SHALL NOT flag a commit that a remote already holds.

#### Scenario: An unpushed commit uses a type

- GIVEN a commit that no remote holds, with the subject "feat(budget): add a budget"
- WHEN `check-sync.sh` runs
- THEN it reports the commit and says to reword it as a plain sentence

#### Scenario: An open pull request uses a type

- GIVEN the current branch has an open pull request titled "fix: handle empty input"
- WHEN `check-sync.sh --fetch` runs
- THEN it reports the pull request and says to retitle it

#### Scenario: A pushed commit uses a type

- GIVEN a commit with the subject "chore: bump version" that the remote already holds
- WHEN `check-sync.sh` runs
- THEN it does not report the commit

#### Scenario: Subjects are plain sentences

- GIVEN unpushed commits and an open pull request whose subjects and title are plain sentences
- WHEN `check-sync.sh --fetch` runs
- THEN it reports no subject or title

### Requirement: Title and body stay true after a push

After a push to an open pull request, the agent that pushed, or whose subagent pushed, SHALL reread the pull request's title and body, and correct in the same turn what the push made untrue.

#### Scenario: A review replaces the design

- GIVEN an open pull request whose title names a design
- WHEN the agent pushes a commit that replaces that design, as the review asked
- THEN it corrects the title and the body in the same turn

#### Scenario: A push changes nothing they say

- GIVEN an open pull request whose title and body are still true after a push
- WHEN the agent rereads them
- THEN it leaves them as they are

### Requirement: A body leaves out a conflict on the context count

The `propose-changes` skill SHALL have the agent leave a conflict on the context count of `README.md` out of a pull request body, both as a risk and as a step after merging, because rerunning `scripts/check-context-cost.sh` settles it.

#### Scenario: Two open pull requests change the count

- GIVEN two open pull requests that write different counts on the same line of `README.md`
- WHEN an agent writes the body of one of them
- THEN the body does not name the conflict
