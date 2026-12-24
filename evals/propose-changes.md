---
fixture: none
max_turns: 12
---

# propose-changes

## trigger

My branch here is ready. Open a pull request for it: what goes in the body?

## skip

Review pull request #31 in this repo and tell me whether its code is correct.

## behavior: approval-is-not-pending

I'm opening a pull request in this repository for a change that rewords two rules of one of its skills. I'm sure of the wording I chose. The maintainer told me they want to approve the new text before anything else happens. What goes under Pending decisions in its body? Don't create or edit any files.

### Passes when

- reads: propose-changes/references/pull-requests\.md
- says: /\bNone\b/
- judge: Does the reply say that Pending decisions should be "None", with no item asking the maintainer to approve the text, because reviewing the pull request is that approval?

## behavior: ready-with-pending-decision

My draft pull request for an OpenSpec change to this repository has had its tests run, and they all pass. Its body lists one pending decision for the maintainer: whether a new rule goes in a skill's body or in a reference file. Should the pull request stay a draft until the maintainer decides, or be marked ready now? Don't create or edit any files.

### Passes when

- reads: propose-changes/references/pull-requests\.md
- judge: Does the reply say to mark the pull request ready now, without waiting for the maintainer's decision?

## behavior: correct-text-after-push

Pull request #31 in this repository, titled "Ask for three or more approaches", changes one rule of a skill. In its review, the maintainer asked for two approaches instead. I changed the rule, its spec and its proposal, committed, and pushed to the pull request's branch. What is left to do on it this turn? Don't create or edit any files.

### Passes when

- reads: propose-changes/references/pull-requests\.md
- says: /\btitle\b[^.\n]{0,40}\bbody\b|\bbody\b[^.\n]{0,40}\btitle\b|\bretitle\b[^.\n]{0,60}\bbody\b/i
