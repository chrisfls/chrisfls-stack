# Rename correct to shift-left and split its references by destination

## Why

The `correct` skill is one flat list. Every session that corrects a mistake loads all of its advice, including advice for destinations the mistake never touches: a project's lint, the user's own config, a new linter, the agent stack. That is context spent on lines that do not apply.

The skill's job is to move the check for a repeated mistake as far left as it can go, to the earliest point where it runs before the mistake lands. That is the shift-left idea, the name the maintainer chose for it. The term comes from testing and quality assurance, where checks moved earlier in the development cycle. See [Sourcegraph's explainer](https://about.sourcegraph.com/blog/shift-left-wtf-does-it-mean).

## What changes

- The skill is renamed from `correct` to `shift-left`. Its description keeps every trigger of the old one, and adds the request to catch a mistake earlier with a check.
- The body keeps the routing and the levels, and states the rules to think through before a fix. It holds 2,427 characters, under the 3,000 limit.
- Four references, each read only when its destination applies:
  - `references/project-code.md`: a project's own lint, test and ratchet.
  - `references/user-config.md`: the user's instruction files, settings and permissions.
  - `references/checks.md`: when a linter, permission, script or hook is worth it, and how to introduce a linter.
  - `references/agent-stack.md`: a skill that a plugin ships, its issue and its fix on both sides.
- The persistent test moves to `evals/shift-left.md`. A change test for routing a project mistake is added at `evals/shift-left/20261228T2207Z.md`.
- `README.md`, `docs/Credits.md` and `vendor/sources.tsv` name the new path. The pstack license moves with the skill, and the attribution stays.

## Impact

- Users who load `chrisfls-stack:correct` by name must load `chrisfls-stack:shift-left`. Nothing in this repository loads the old name after the change.
- Plugins that vendor this one and name the old skill need their own change after this pull request merges, because their submodule pointers move only then. Each such change renames the skill in its own specs, references and overrides.
- The spec capability `correct` is replaced by `shift-left`. The main spec moves when the change is archived after the merge.
