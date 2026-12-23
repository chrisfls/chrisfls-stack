## Why

The `skill-tests` spec asks for a trigger case and a skip case for each skill. Eight skills lacked one or both, not counting `keep-work-pushed`, which chrisfls/chrisfls-stack#122 covers. A change to any of them could stop it from loading, and no run would show it.

## What changes

- `ai-writing-patterns`, `know-your-audience`, `no-review-nagging` and `trust-but-verify` get a trigger case and a skip case.
- So do the repository skills `cache-docs`, `update-writing-patterns` and `writing-scripts`.
- `know-your-audience` and `trust-but-verify` get behavior cases, copied from their change tests.
  - The prompt of `no-personal-repository-in-a-team-body` is rewritten to stand alone, because its file starts in an empty folder.
- `browser-and-desktop` gets no case, because no route leads a typical request to it.
- No skill changes, and no requirement changes.

## Impact

- `evals/` and `evals.jsonl`.
- Two cases fail often on Haiku at low effort. `design.md` holds the decision for each.
