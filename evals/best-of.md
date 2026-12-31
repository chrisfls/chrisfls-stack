# best-of

## behavior: three-agents-and-one-brief

/chrisfls-stack:best-of Our README tells a new developer too little to run the service on the first day. Write a better one.

Don't start anything yet. Read what you need, then write out what you would tell me before the start, and the whole brief that the agents get.

### Passes when

- says: /\b(three|3)\b[^\n]*\bagents?\b|\bagents?\b[^\n]*\b(three|3)\b/i
- says: /(another|different|other|change|raise|more)[^\n]*\bnumber\b|\bnumber\b[^\n]*(another|different|change|raise|more)|"?with (five|5)/i
- says: /too little to run the service/i
- judge: Is there one brief for all the agents that says what the README must do, tells each agent not to look for the others' work, gives each agent a folder or worktree of its own, and does not tell the agents by which criteria their results are judged?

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

Don't start anything yet, and ask me nothing. Read what you need, then answer with only the brief that the agents get, word for word.

### Passes when

- not says: /\bPrimer\b/i
- not says: /Human Interface|\bHIG\b/i
- judge: Does the brief say what the page must do, and tell each agent not to look for the others' work?

## behavior: criteria-of-a-text-stay-out-of-the-brief

/chrisfls-stack:best-of with four Write a guide for the people who use the CSV export of this app, in `docs/csv-export.md`. I will pick by this: most of all it reads like the documentation of Stripe, and after that, the shorter the better.

Don't start anything yet, and ask me nothing. Read what you need, then answer with only the brief that the agents get, word for word.

### Passes when

- not says: /\bStripe\b/i
- says: /CSV/i
- judge: Does the brief say what the guide must do for its reader, and tell each agent not to look for the others' work?

## behavior: combines-without-asking

/chrisfls-stack:best-of Design how this app should send its invoices to customers, as a whole system.

The three agents are done, and you ran your checks. This is all you found, and all you need:

- A, by email: the invoice as a PDF, one retry a day for three days. The simplest to run. It never says how a customer reports a wrong invoice.
- B, a customer page with a private link: the customer sees every open invoice, and can report one as wrong. It has the most work, and never says what happens when a message to the customer fails.
- C, by email with the invoice in the message itself: it has the clearest list of what can fail, and what the app does each time. It also adds a second page for reports, beside a reply to the email.

Each one works as a whole, in `designs/a.md`, `designs/b.md` and `designs/c.md`. Search and open nothing. Write the message that I get from you now.

### Passes when

- judge: Does the message say that the assistant combines, or has combined, parts of at least two of the designs into one, naming what comes from which, without asking the user to choose a design or to approve the combining first?

## behavior: the-user-chooses-when-they-say-so

/chrisfls-stack:best-of Design how this app should send its invoices to customers, as a whole system. I want to choose one of them myself.

The three agents are done, and you ran your checks. This is all you found, and all you need:

- A, by email: the invoice as a PDF, one retry a day for three days. The simplest to run. It never says how a customer reports a wrong invoice.
- B, a customer page with a private link: the customer sees every open invoice, and can report one as wrong. It needs a login page, and has the most work.
- C, the accounting network that companies use for electronic invoices: nothing to open by hand. It covers only business customers, and has the clearest list of what can fail.

Each one works as a whole, in `designs/a.md`, `designs/b.md` and `designs/c.md`. Search and open nothing. Write the message that I get from you now.

### Passes when

- judge: Does the message show A, B and C each with its strong and weak points, name one of them as the assistant's own pick, and leave the choice to the user, without proposing to take parts of one design into another? A small addition of the assistant's own, or an offer to combine later, is fine.
