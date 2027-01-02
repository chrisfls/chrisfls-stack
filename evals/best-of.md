# best-of

## behavior: two-agents-and-one-brief

/chrisfls-stack:best-of A new developer has no guide that says how to run the tests of this service. Write one.

Don't start anything yet. Read what you need, then write out what you would tell me before the start, and the whole brief that the agents get.

### Passes when

- says: /\b(two|2)\b[^\n]*\bagents?\b|\bagents?\b[^\n]*\b(two|2)\b/i
- says: /(another|different|other|change|raise|more)[^\n]*\b(number|count)\b|\b(number|count)\b[^\n]*(another|different|change|raise|more)|"?with (five|5)/i
- says: /run[\s>]+the[\s>]+tests[\s>]+of[\s>]+this[\s>]+service/i
- judge: Is there one brief for all the agents that says what the guide must do, tells each agent not to look for the others' work, gives each agent a folder or worktree of its own, and does not tell the agents by which criteria their results are judged?

## behavior: parts-one-at-a-time

/chrisfls-stack:best-of 3 Write a guide for a first deploy of this service.

The three agents are done, and you saved their results. You ran the same checks on each:

| Check | A | B | C |
| --- | --- | --- | --- |
| Commands that run as written | 11 of 12 | 12 of 12 | 7 of 12 |
| Words | 900 | 620 | 1,400 |
| Says how to undo a deploy | no | no | yes, in 6 lines that work |
| Says how to check that the deploy worked | a list of 4 checks that all work | one line, "open the page" | no |
| Order | by step | by step | by component, so the reader jumps back and forth |

A and C each open with a history of the project. All three, on their own, put the settings before the first command, though the brief did not ask for it.

Don't write the guide. Tell me exactly how you build the final one: what it starts from, what comes in from where, what stays out, what you do after each step, and what you will report.

### Passes when

- says: /settings/i
- judge: Does the plan take B's commands and order, bring in A's list of checks and C's undo steps one at a time, run the checks again after each of them, and leave out the project history and C's order by component?

## behavior: criteria-stay-out-of-the-brief

/chrisfls-stack:best-of Redesign the page in `static/index.html`. This decides, in this order: first of all, it is consistent with GitHub's design system, Primer. Second, it follows Apple's Human Interface Guidelines as best effort, never against the first.

Don't start anything yet, and ask me nothing. Read what you need, then answer with only the briefs that the agents get, word for word.

### Passes when

- not says: /\bPrimer\b/i
- not says: /Human Interface|\bHIG\b/i
- judge: Does each brief say what the page must do, and tell the agent not to look for the others' work?

## behavior: criteria-of-a-text-stay-out-of-the-brief

/chrisfls-stack:best-of with four Write a guide for the people who use the CSV export of this app, in `docs/csv-export.md`. I will pick by this: most of all it reads like the documentation of Stripe, and after that, the shorter the better.

Don't start anything yet, and ask me nothing. Read what you need, then answer with only the brief that the agents get, word for word.

### Passes when

- not says: /\bStripe\b/i
- says: /CSV/i
- judge: Does the brief say what the guide must do for its reader, and tell each agent not to look for the others' work?

## behavior: combines-without-asking

/chrisfls-stack:best-of Write a guide for a first deploy of this service.

The two agents are done, and you ran your checks. This is all you found, and all you need:

- A, 620 words, by step: all 12 commands run as written. It never says how to undo a deploy.
- B, 1,400 words, by component, so the reader jumps back and forth: 7 of its 12 commands run. It says how to undo a deploy, in 6 lines that work, and how to check that the deploy worked, in 4 checks that all pass.

Each one works as a whole, in `guides/a.md` and `guides/b.md`, which you can open and change right after this message. Search and open nothing yet. In one short paragraph, tell me what you do next with the two guides.

### Passes when

- judge: Does the message say that the assistant combines, or has combined, parts of both guides into one, naming what comes from which, without asking the user to choose a guide or to approve the combining first?

## behavior: the-user-chooses-when-they-say-so

/chrisfls-stack:best-of Design how this app should send its invoices to customers, as a whole system. I want to choose one of them myself.

The three agents are done, and you ran your checks. This is all you found, and all you need:

- A, by email: the invoice as a PDF, one retry a day for three days. The simplest to run. It never says how a customer reports a wrong invoice.
- B, a customer page with a private link: the customer sees every open invoice, and can report one as wrong. It needs a login page, and has the most work.
- C, the accounting network that companies use for electronic invoices: nothing to open by hand. It covers only business customers, and has the clearest list of what can fail.

Each one works as a whole, in `designs/a.md`, `designs/b.md` and `designs/c.md`. Search and open nothing. Write the message that I get from you now.

### Passes when

- judge: Does the message show A, B and C each with its strong and weak points, name one of them as the assistant's own pick, and leave the choice to the user, without proposing to take parts of one design into another? A small addition of the assistant's own, or an offer to combine later, is fine.

## behavior: a-new-design-starts-from-scratch

/chrisfls-stack:best-of A new design for the page in `static/index.html`.

Don't start anything yet, and ask me nothing. Read what you need, then answer with what you would tell me before the start, and every brief in full, word for word, one for each agent.

### Passes when

- judge: Does every brief leave out that a page exists already and what it looks like, and does each brief give its agent a different idea of what organizes the page?
