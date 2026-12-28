# Tasks

- [x] 1.1 Rename `skills/correct/` to `skills/shift-left/` with `git mv`, its license included.
- [x] 1.2 Rewrite `skills/shift-left/SKILL.md` as a router with the levels and the rules to think through before a fix.
- [x] 1.3 Write `references/project-code.md`, `references/user-config.md`, `references/checks.md` and `references/agent-stack.md`.
- [x] 1.4 Rename `evals/correct.md` to `evals/shift-left.md` with `git mv`, and change its heading.
- [x] 1.5 Update `README.md`, `docs/Credits.md` and `vendor/sources.tsv` to the new path.
- [x] 1.6 Run `claude plugin validate .` and the repository checks: placement, readme, overrides, frontmatter, skill size and subjects. The validator's warnings about the marketplace description, version and icon were there before this change.
- [x] 1.7 Run the change test `evals/shift-left/20261228T2207Z.md`: 5 of 6 runs pass, and 4 are needed.
- [x] 1.8 Run the persistent cases of `evals/shift-left.md`, and every trigger and skip of the layer, because the description changed: all pass, and the only cases under 3 of 3 pass at 2 of 3.
- [ ] 1.9 After the pull request merges: archive this change, so that `openspec/specs/shift-left/` replaces `openspec/specs/correct/`.
- [ ] 1.10 After the merge: each plugin that vendors this one renames the skill in its own files, in its own change, when it moves the pointer.
