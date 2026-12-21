# Create a layer plugin with one command

## Why

Issue #83. Building a layer plugin by hand takes a dozen steps from `docs/Building-on-it.md`, and building one on another layer plugin, a third layer, has no guide at all: which plugins each layer must name, how each harness loads three plugins, and how a change in a lower layer gets committed and pushed. A generator of skills may also need a fresh layer plugin to write into, so the result must be ready for skills from the first commit.

## What changes

- `scripts/create-layer-plugin.sh <folder> <base Git URL>` creates a layer plugin in a new folder or an empty repository. It adds the base as a submodule at `vendor/<base>`, writes the manifests of Claude Code, Codex and Antigravity, copies the adapter, links the repository skills of every layer below, writes an index template, an `AGENTS.md` that imports the base's, a `CLAUDE.md`, and a repository skill, `commit-<layer plugin>`, that commits and pushes a change from the innermost repository outward. It stages the files and commits nothing.
- The base can be chrisfls-stack or any layer plugin of it, private or public, as long as its Git URL works.
- A new command skill, `create-layer-plugin`, asks for what the request leaves out, runs the script, and commits and pushes the result.
- `scripts/skill-index.sh` leaves unwritten an index that no skill joins yet, instead of failing, so that a new layer plugin passes its checks before its first skill. An index that was written and then lost its last skill still fails.
- `docs/Building-on-it.md` gets a section on layers: the command, and how each harness loads a layer plugin built on another layer plugin.

## Impact

- Capability `layer-plugins`: two new requirements. See the delta.
- One new command skill. It is hidden, so the context cost does not change.
- Layer plugins built by hand keep working. Nothing changes for them unless they run the script.
- No new dependency: the script needs Bash and Git.
