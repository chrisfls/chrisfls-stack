<!-- provisional name: layered-skill-settings -->
# Let each layer set part of a skill's settings, and the user finish them

## Why

Some skills hold a general method whose settings differ by company and by person, such as which sources a report reads, its sections and its style. Today a layer plugin changes such a skill only with an override that rewrites in prose what differs. When two layers each change a different setting, the top override must restate the lower one's changes, or the agent must reconcile two prose lists. A user without a layer plugin of their own cannot change the skill at all.

## What changes

A convention for settings that stack across layers. It is written down in the `override-skills` repository skill and in `docs/Building-on-it.md`, with a small made-up example skill. No installed skill or script changes; only the test script learns to load test-only skills.

- A configurable skill names each of its settings, with its default, in a `## Settings` section of its body. A setting with no default says so, and the skill asks for it.
- A layer plugin may set some of the settings with a short override. Its only difference names a settings file in the override's own folder.
- The user may set any of them in a file of their own, `${XDG_CONFIG_HOME:-~/.config}/<plugin that owns the skill>/<skill>.md`, outside every plugin. It holds only what the user chose.
- Every source is optional, and the sources combine. With no layer and no user's file, the defaults apply. A value that belongs to one person goes in their own configuration, their file or a layer plugin that only they install, never in one that others install. A value too private to ship goes in the user's file.
- Every settings file is a Markdown list, `- <Setting>: <value>`, that the agent reads.
- Before its first step, the skill reads the defaults, then each layer's file from the lowest layer up, then the user's file. For each setting the last file that sets it wins, and a list replaces the list before it.
- When a setting with no default has no value, the skill asks the user and offers to save the answer in the user's file. In an unattended run it writes nothing, and stops with the list of missing settings. A user changes a setting by editing their file or by asking the skill to change it. There is no separate configuration skill.
- `docs/Building-on-it.md` gets a section that walks through a made-up skill, `changelog-entry`, with a layer's override and a user's file. The skill exists only in that page and in a test fixture, and is never installed.

## Impact

- Files: `.agents/skills/override-skills/SKILL.md`, a new reference beside it, `docs/Building-on-it.md`, test-only skills and a setup script in `evals/fixtures/`, `scripts/skill-test.sh`, which loads them, and three change tests. The `layer-plugins` spec gains the requirements in this change's delta, and the `skill-tests` spec gains the setup script and test-only skills.
- Users of the plugin see nothing new until a skill adopts the convention. Layer plugins that build on this one can adopt it for their own skills too.
- The existing limit of overrides still holds: an agent that loads the configurable skill by its own name, without its override, misses the layers' settings. It still reads the user's file and the defaults.
- To undo it, revert the commits. No installed skill depends on it yet.
