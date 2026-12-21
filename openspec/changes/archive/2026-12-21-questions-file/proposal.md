# Keep open questions in a file instead of asking them again

## Why

`tldr-digest` puts each open question at the end of the reply. A question the user has not answered yet has no other home, so an agent that leads child agents asks it again in every reply that a child's report triggers. In one session the maintainer asked for all open questions in one place, because they had come out of order. From then on each reply asked one new question and repeated the three unanswered ones word for word, renumbered from 1–3 to 2–4. The maintainer then answered "question 1" meaning a different question in two replies. The maintainer called the repetition the worst part of working with subagents, and asked for a file to edit or a page to answer in instead.

A Stop hook that blocks a reply repeating an earlier question would need the earlier reply, and only Claude Code has such a hook, so the fix removes the cause: a question that stays open lives in a file the user edits, not in replies.

## What changes

- `tldr-digest` asks a question in the reply only once, and only when it is the only open question and no child agent or background work can report before the user answers. Every other open question goes in a questions file, and the reply ends with the file's path, how many questions are open, and the titles of new or changed ones.
- A new reference, `skills/tldr-digest/references/questions-file.md`, says where the file lives, its header, its `**Answer:**` lines, its stable question numbers, when to read it, and how to mark a question that new facts changed.
- `tldr-digest`'s rule "Ask each question only there, not also earlier in the reply" goes, since the new rules cover it.
- The README's catalog row for `tldr-digest` mentions the file.

## Impact

- `skills/tldr-digest/SKILL.md`, its new reference, the README, a new `open-questions` spec, and a new behavior case in `evals/tldr-digest.md`.
- `straight-answers` keeps "Ask each question once, after the work you wait for has reported", which still holds. `orchestrate` stays as it is, since `tldr-digest` owns how questions are asked.
- A user who drives the agent from another machine may not reach the agent's temporary folder. They can still answer in the chat, which the agent reads against every question in the file.
- To undo it, revert the commit.
