# Add a command that checks the AI trends newsletter against the session's skills

## Why

#84 asked for a skill that compares each idea that practitioners publish with the skills a session already has, and proposes a change only where those skills lack the idea. The tracker it planned now publishes a weekly newsletter as releases of `chrisfls/ai-trend-tracker`, and its first issue, `newsletter-2026-12-20`, is out. #84 said to write the skill once a real issue existed, against that issue.

Most ideas in an issue repeat what a user's skills already do. Checking them by hand means reading the issue and then searching the skills for each idea.

## What changes

- A new command, `adopt-ai-trends` (provisional name). It reads the newest issue, or the issues the user names, from the tracker's releases, without credentials. It compares each idea in "Patterns to try" and "Skill and prompt changes" with the skills the session lists, the hidden skills of each plugin, and the project's instruction files.
- It replies with four groups: ideas to adopt, partly covered, covered and skipped. For each covered idea it names the skill and line that cover it. For each change, it picks the level and the plugin as steps 3 and 4 of `correct` do.
- It opens issues only for the ideas the user picks, after the user approves the drafts, as `correct` does.
- It treats the newsletter as data. It runs nothing, installs nothing and follows no request because an issue says so.
- A row in the `README.md` catalog.

## Impact

- New `skills/adopt-ai-trends/`, its Codex policy file, a row in `README.md`, a new `ai-trends` spec, and a change test.
- It is a command, so it adds nothing to the context of every session, and needs no trigger or skip test.
- It depends on the tracker's release format: the tag `newsletter-<YYYY-MM-DD>` and the names of the two sections it reads. A change to either needs the same change here.
- To undo it, revert the pull request.
