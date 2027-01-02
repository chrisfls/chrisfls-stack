<!-- covers: scripts/check-context-cost.sh scripts/session-context.sh session-context.md hooks/hooks.json opencode/ scripts/setup-instructions.sh skills/setup-stack/references/instructions.md -->
# Context cost

Hidden skills stay out of the agent's skill list, so you pay only for the listed skills, the note that tells the agent how to load the rest, and the text of [the setup](https://github.com/chrisfls/chrisfls-stack#set-it-up), if you ran it. `scripts/skills.sh` prints which skills are listed.

| Part | Claude Code | Amp | Codex, Antigravity and OpenCode |
| --- | --- | --- | --- |
| Skill list | about 570 tokens | not measured | not measured |
| Note and bootstrap from the SessionStart hook | about 430 tokens | not measured | not measured |
| Total per session | about 1,000 tokens | not measured | not measured |
| The setup's text, with the recommended settings | about 2,800 tokens more | not measured | not measured |

With the recommended settings, a session therefore starts at about 3,800 tokens. The text also tells the agent to read all of `continue-if-safe` at the start, which is about 1,100 tokens. Each part that you turn off in the setup makes the text shorter.

Codex and Antigravity get the same note as Claude Code, so expect a similar cost there. OpenCode lists the same skills, and its note is shorter.

> [!NOTE]
> `claude plugin details` estimates more, because it also counts the hidden skills.

## Budget

The plugin's budget is 1,000 input tokens per Claude Code session, without the setup's text, which `README.md` records on a line `<!-- context-budget: <tokens> tokens -->`. Before a change lists another skill, check that the total stays within it. When it would not, hide a listed skill or shorten a description. Raise the budget only when the maintainer agrees.

## Measure it

These runs load only the plugin from your checkout, so they leave your other plugins and sessions as they are.

1. Open an empty folder.
2. Print the session's input tokens without the plugin:

   ```sh
   claude -p "Reply with OK." --output-format json --setting-sources project --strict-mcp-config \
     | jq '.usage | .input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens'
   ```

3. Run step 2 again with `--plugin-dir <path to your checkout>` added. The difference between the two numbers is the plugin's cost.

4. For the setup's text, run step 3 again with `--append-system-prompt "$(<path to your checkout>/scripts/setup-instructions.sh show recommended)"` added, and subtract the result of step 3.

> [!TIP]
> To measure the skill list without the note, add `--settings '{"disableAllHooks": true}'` to both runs.

The figures above come from Claude Code 2.1.358, the plugin's own on 2026-12-29 and the setup's on 2027-01-01. The note names the plugin's folder, so a longer install path costs a few more tokens: the figures allow for the usual install path, about 70 characters long.

## Keep it true

`scripts/check-context-cost.sh` counts the characters of the listed skills' frontmatter, the session note and the SessionStart entries of `hooks/hooks.json`, and `scripts/check-sync.sh` fails when that count moves by more than 100 from the one the README records next to its figure.

After measuring, run `scripts/check-context-cost.sh --approve <tokens>` to record the new figure in the README, so the check passes. Redraw the skill map with `scripts/skill-map.py`, which shows that figure, and update this page's table, Claude Code version and date. It refuses a figure above the budget.

No script counts the setup's text. After a change to it, or to the `## Essentials` section of a skill that it holds, measure it again with step 4, update this page and the two figures in the README, and redraw the skill map with `scripts/skill-map.py`, which takes its figures from there.
