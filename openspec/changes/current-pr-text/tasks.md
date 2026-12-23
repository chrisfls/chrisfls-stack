# Tasks

## 1. The skills

- [x] 1.1 Load `propose-changes` for a push to a pull request too
- [x] 1.2 Add the rule to `references/pull-requests.md`
- [x] 1.3 Bring the body of `SKILL.md` under 3,000 characters
- [x] 1.4 Add the rule to `skills/keep-work-pushed/SKILL.md`, for every project

## 2. Tests

- [x] 2.1 Fix test `evals/propose-changes/20261222T2149Z.md`: what is left to do after a push that replaced the design
- [x] 2.2 Copy the test into the skill's persistent tests
- [x] 2.3 Rerun every trigger and skip of the repository skills, since the description changed. No other test loads these skills.
- [x] 2.4 Fix test `evals/keep-work-pushed/20261223T0158Z.md`: a push in a user's project that makes the body untrue
- [x] 2.5 Copy it into the persistent tests of `keep-work-pushed`, and rerun them

## 3. After it lands

- [ ] 3.1 Archive this change on `master`
