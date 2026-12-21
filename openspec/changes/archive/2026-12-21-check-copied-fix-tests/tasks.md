# Tasks

## 1. Check

- [x] 1.1 In `scripts/skill-test.sh check`, report each fix test the range adds without a copy in `evals/<skill>.md`, and say so in the script's header.
- [x] 1.2 Run it in a sandbox: a branch that adds a fix test without a copy, with a behavior copy, with a copy whose prompt differs, with a trigger copy, and an `expect: skip` test with a skip copy. Run it over the whole history too, where it should name only the fix tests known to be uncopied.

## 2. Brainstorm

- [x] 2.1 Copy `evals/brainstorm/20261220T1838Z.md` into a new `evals/brainstorm.md` as `## behavior: three-or-more-approaches`.
- [x] 2.2 Run it with `scripts/skill-test.sh run brainstorm`, on Haiku at low effort, and keep its result in `evals.jsonl`.
