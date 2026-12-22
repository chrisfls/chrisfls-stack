## Why

Open questions live in a questions file, in the session's scratch folder, and the user answers each on its `**Answer:**` line. To see or answer them, the user must open that file. From a remote machine, such as a cloud sandbox or a runner driven from another computer, the scratch folder may be out of reach, and answering in the chat means retyping each question's number and option by hand without seeing them.

## What changes

- A new command skill, `questions`, that only the user starts, with `disable-model-invocation: true`:
  - Without arguments, it lists the open questions of the questions file in the chat: each one's number, title and options, short.
  - With arguments, such as `5=1 7=2`, or the user's own words after a number, it writes each answer on its question's `**Answer:**` line, then acts on each one as `tldr-digest`'s `references/questions-file.md` says for answers.
  - It finds the file as that reference says, and says in one line when there is no file or no open question.
- `skill-test.sh` takes `fixture: <name>` too, which starts a test in a copy of `evals/fixtures/folders/<name>/`, so that a test can start with a questions file that an earlier turn wrote.

## Impact

- New: `skills/questions/`, with the `agents/openai.yaml` that `scripts/codex-skill-policy.sh` writes for a hidden skill, and its README row.
- Changed: `scripts/skill-test.sh`, the `open-questions` spec, which gains a requirement, and the `skill-tests` spec, whose fixture requirement allows a folder of prepared files.
- Every harness can start the command with arguments: Claude Code as `/chrisfls-stack:questions 5=1`, Amp from the command palette, then the arguments in the prompt, Codex as `$chrisfls-stack:questions 5=1`, Antigravity as `/questions 5=1`, and OpenCode as `@questions 5=1` in a prompt.
