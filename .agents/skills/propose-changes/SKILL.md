---
name: propose-changes
description: Use when proposing a change to this repository, writing or archiving an OpenSpec change or spec, or opening a pull request here.
---

# Propose changes

`openspec/` holds, in [OpenSpec](https://openspec.dev/)'s format, specs of what the repository provides and a folder for each change in progress. Every pull request follows `.github/pull_request_template.md`.

## Before the work

1. Archive each change in `openspec/changes/` whose pull request has merged, as "Archive" says, in a commit of its own on `master`.
   - Then publish the wiki, as "The wiki" says, when a merged pull request changed `docs/`.
2. A change that adds, changes or removes a requirement gets `openspec/changes/<name>/`, with a short kebab-case name:
   - `proposal.md`: why, what changes, and the impact.
   - `tasks.md`: the steps, as `- [ ] 1.1` checkboxes. Tick each as it is done.
   - `design.md`, only when a choice needs its reasons.
   - `specs/<capability>/spec.md`, the delta: `## ADDED Requirements`, `## MODIFIED Requirements` with each requirement's full new text, or `## REMOVED Requirements` with why. A new capability starts with `## Purpose`.
3. Each requirement is `### Requirement: <name>`, says SHALL or MUST, and has at least one `#### Scenario:` of GIVEN, WHEN and THEN bullets.
4. A change that alters no requirement, such as a typo fix, needs no folder. Its change tests say `change: none`.

Specs grow with the changes that touch them. Never back-fill specs for behavior no change touches.

## The CLI

Write specs and changes by hand. Nothing needs OpenSpec's CLI. With Node 22.20 or later, check them with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.3.0 validate --all --strict`. Never run `openspec init` or `openspec update`: they write about 100 KB of skills into the user's agent folders.

## Archive

With the CLI, run `npx -y @fission-ai/openspec@2.3.0 archive <name> --yes`. By hand, apply each delta to `openspec/specs/<capability>/spec.md` and move the folder to `openspec/changes/archive/<YYYY-MM-DD>-<name>/`.

## Across repositories

A layer plugin that vendors this plugin keeps its own `openspec/`. Its spec of a capability builds on the spec of the same name here, and states only what it adds. A change that needs both gets one folder in each repository, with the same name, proposed here first. The layer plugin's proposal links this repository's change and pull request.

## The wiki

`docs/<Page>.md` is the source of each page of the repository's GitHub wiki. Never edit the wiki itself: `scripts/publish-wiki.sh` makes it the same as `docs/` on `master`, and removes a page that `docs/` lacks.

- Each page opens with `<!-- covers: <path> ... -->`, the repository paths it describes, or `<!-- covers: -->` for none. A commit that changes a covered path changes the page too, or carries the trailer `Docs: unchanged (<reason>)`. `check-sync.sh` fails for a commit that does neither.
- Link between pages as the wiki does, `[text](Page-name#anchor)`, without `.md`.
- After a pull request that changed `docs/` merges, run `scripts/publish-wiki.sh` from `master`. `check-sync.sh --fetch` fails until the wiki matches.

## The pull request

Before opening a pull request, writing its body, changing its draft state or posting its test results, read `references/pull-requests.md`.
