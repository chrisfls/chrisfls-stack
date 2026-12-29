# Linters, permissions, scripts and hooks

Read this before you introduce a check, or before you choose level 4. A check runs before the mistake lands, so it beats prose. But every session that loads it pays for it, and a check that blocks correct work gets switched off, after which it blocks nothing.

## When a check is worth it

Add one only for a strong reason:

- Harm that no later step undoes, such as a deleted branch or a message that reached people.
- A rule that was already sharpened and then failed again.

A rule the agent read and did not follow is not yet a reason for a check. Sharpen it first, at level 2, and see whether the mistake recurs.

## What a good check does

- Its error names the fix: the command, or the line to write instead, not only the rule it broke.
- Its scope is narrow enough that correct work passes.
- A change test replays the failing request against it, and fails without the check.

## Introducing a linter

- Read `project-code.md` first, because the project may already have one.
- Choose the linter that the project's language already uses, and run it in CI.
- When the code already has hits, start with the ratchet from `project-code.md`, not a rule that fails the build at once.
- Never add a second linter to cover the same concern.

## Permissions and hooks

- In the user's own config, follow `user-config.md`.
- In a plugin, a hook is a change to every user of it. Give it a stated reason in the commit message.
