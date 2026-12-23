## MODIFIED Requirements

### Requirement: Reads through Bash count

`reads: <regex>` and the generated `loaded` grader MUST match a Bash command that names a matching file, such as `cat`, as well as a Read of it. The `loaded` grader MUST also match a command that prints the skill's `SKILL.md` without naming the file, such as a loop over skill names.

#### Scenario: An agent reads a reference with cat

- GIVEN a case with `reads: know-your-audience/references/pull-requests\.md`
- WHEN the agent runs `cat` on that file and never uses Read
- THEN the grader passes

#### Scenario: An agent reads several skills in a loop

- GIVEN a case that expects `pre-commit-checks` to load
- WHEN the agent runs `for s in pre-commit-checks know-your-audience; do cat "$s/SKILL.md"; done`
- THEN the `loaded` grader passes
