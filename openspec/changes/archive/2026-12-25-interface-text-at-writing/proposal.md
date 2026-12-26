# Read the rules for interface text before the code

## Why

The persistent test `interface-text-rules` of `no-gold-plating` passes 7 of 24 runs on Haiku at low effort, and 5 of 12 at medium, so medium effort does not fix it. Two causes:

- **The test.** Its prompt forbids editing the file, which no-gold-plating's readers normally do. When a request allows the edit, the same agent reads the rules more often: 6 of 6 for the same kind of button. The test also checks only that the agent opened `references/interface-text.md`, never what the page says, and its readers are beginners, for whom the rules keep the explanations.
- **The rule.** "Before you write text" comes true several steps after the agent reads it. In between it reads the code, and some agents then write the page without the rules.

## What changes

- `no-gold-plating` has the agent read `references/interface-text.md` as soon as it has read the skill, before the code.
- The persistent test asks for a side panel in a spreadsheet program, whose users save workbooks all day. It fails when the panel tells them to save, as in the case that led to the rule: a plugin that said "Save to update the game".

In 24 trial runs of the new prompt, the 5 agents that did not read the rules all told the users to save, and the 19 that did never told them.

## Not in this change

- A higher effort for the test. The gain at medium is within chance, and high was not tried on the current skill.
- The agents that never load `engineering`, and so never see the rule: 3 of 24 trial runs.

## Impact

- `interface-text`: one requirement changes.
- The skill `no-gold-plating` and its persistent test.
- On the old prompt the new wording changes nothing, 2 of 12 runs, because of the first cause.
