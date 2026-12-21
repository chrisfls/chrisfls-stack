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
