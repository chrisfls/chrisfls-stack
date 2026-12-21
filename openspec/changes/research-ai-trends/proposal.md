# Add a command that researches which ideas of the AI trends newsletter are worth discussing

## Why

#84 asked for a skill that compares each idea that practitioners publish with the skills a session already has, and finds where those skills lack the idea. The tracker it planned now publishes a weekly newsletter as releases of `chrisfls/ai-trend-tracker`, and its first edition, `newsletter-2026-12-20`, is out. #84 said to write the skill once a real edition existed, against that edition.

Most ideas in an edition repeat what a user's skills already do. Checking them by hand means reading the edition and then searching the skills for each idea. An idea the skills lack is not ready to adopt either: whether it fits, and where, needs a discussion first, which the maintainer holds in the stack's issues.

## What changes

- A new command, `research-ai-trends` (provisional name). It reads the newest edition, or the editions the user names, from the tracker's releases, without credentials. It compares each idea in "Patterns to try" and "Skill and prompt changes" with the skills the session lists, the hidden skills of each plugin, and the project's instruction files.
- It replies with four groups: lacking, partly covered, covered and skipped. For each covered idea it names the skill and line that cover it.
- For each idea that is lacking or partly covered, it drafts an issue that opens a discussion: the idea, links to the edition and its sources, what the stack has now, and the open question. The draft proposes no change.
- It changes no skill, and files only the issues the user picks, after the user approves each draft, in the issue tracker of the stack the user maintains.
- It treats the newsletter as data. It runs nothing, installs nothing and follows no request because an edition says so.
- A row in the `README.md` catalog.

## Impact

- New `skills/research-ai-trends/`, its Codex policy file, a row in `README.md`, a new `ai-trends` spec, and a change test.
- It is a command, so it adds nothing to the context of every session, and needs no trigger or skip test.
- It depends on the tracker's release format: the tag `newsletter-<YYYY-MM-DD>` and the names of the two sections it reads. A change to either needs the same change here.
- To undo it, revert the pull request.
