# Describe a pull request with its state

## Why

An agent described a pull request as open, with its design and its tests, and did not say that it conflicted with `master` and that its head had no checks. The maintainer noticed that something was wrong with it before the agent did. `straight-answers` said to describe a pull request from its diff, so the agent never looked at the state.

## What changes

- The line of `straight-answers` on describing a pull request covers its merge state and checks too, and has the reply say a conflict and checks that failed or are missing.

## Impact

- `skills/straight-answers/SKILL.md`, one line longer, and the reason of another line cut, for 35 characters more.
- The fixture's stand-in for `gh` gets a pull request that conflicts and has no checks, and answers `gh pr diff`.
