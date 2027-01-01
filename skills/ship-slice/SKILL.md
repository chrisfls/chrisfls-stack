---
name: ship-slice
description: Use when taking a change from the request to a pushed branch, or to a pull request with the `pr` flag, or when correcting the writing that a branch or its pull request adds.
disable-model-invocation: true
metadata:
  owner: ship-task
---

# Ship slice

A slice is the part of a ticket, or of a change with no ticket, that one branch and its pull request hold. Shipping it delivers this thread's branch, pushed and checked, and its pull request only with the `pr` flag, which the user or your brief sets, such as `ship-slice pr`. How to make the change is left to the agent.

## Deliverables

Deliver each, in this order:

1. When the branch's pull request is open, address its review feedback first, as [[skill:address-code-reviews]] says.
2. Write or update the documents the project asks for, before any code, as [[skill:know-your-audience]] says for docs.
3. Make the change, and prove it with the tests that cover it. Only a run of the changed code is proof, not a passing build or a subagent's report.
   - For a change that shows in the UI, take a screenshot or a recording, unless in a hurry.
   - Check its side effects: the saved record, the email sent, the audit or log row.
   - Rerun a check that was too easy, such as an emulator or a mock, in the real environment, unless in a hurry.
4. Correct the text the branch adds in `git diff origin/<base>...HEAD`, as [[skill:know-your-audience]] says, then push the branch, as [[skill:keep-work-pushed]] says. Leave pushed commit messages, since rewriting them needs a force-push: list the ones to fix.
5. With the `pr` flag, open or update the pull request, as [[skill:harnesses]] and `chrisfls-stack:ask-before-notifying` say. Read it back, such as with `gh pr view <number> --json url,isDraft,baseRefName,labels` and `gh pr diff <number> --name-only`, and fix each wrong field:
   - a title and body as [[skill:know-your-audience]] says, and a demo video when `references/demo-video.md` says it deserves one, unless in a hurry;
   - the labels the repository's pull request guide asks for, and the user as assignee;
   - in a stack, every title ending with ` (N/TOTAL)`, updated when the total changes.
6. With the `pr` flag, wait for CI, as [[skill:harnesses]] says. Fix and push the failures this branch causes, and report the others. Then restack the branches above this one, as [[skill:restack]] says.
7. End with a report: a "Not verified" list of the flows and cases you could not check and why, reruns skipped in a hurry included, then one line another thread can read, `Branch <name>, head <SHA>` or `PR <full URL>, head <SHA>, checks <state>, reviews <state>`, then the demo video's path when there is one, then the next step.

## Rules

- Start where earlier work stopped, as [[skill:resume-work]] says.
- Ask the user only about product behavior they leave open.
- Work only in this checkout, as `chrisfls-stack:stay-in-your-lane` says.
- In a stack, merge in the commits of the branch below before making the change, as [[skill:restack]] says.
