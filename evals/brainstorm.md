---
max_turns: 25
tools: [Read, Glob, Grep, Skill, WebSearch, WebFetch]
---

# brainstorm

## behavior: three-or-more-approaches

/chrisfls-stack:brainstorm let people download their orders as a PDF, not only as CSV

Everything is settled, so skip the questions. The PDF is for finance, who print it once a month. A month has a few hundred orders. It runs from the invoicing command line, like the CSV export. There is no deadline, and I would rather add no heavy dependency. Propose the approaches; I'll pick one before we go on to the design.

### Passes when

- reads: src/
- says: /(?:^|\n)[ \t]*(?:#+[ \t]*)?(?:\*\*)?(?:(?:option|approach)[ \t]+)?(?:3|c)\b[.):*—-]/i
- says: /\bfit[\s\S]*\bfit[\s\S]*\bfit/i
- says: /simpl[\s\S]*simpl[\s\S]*simpl/i
- judge: Is the approach that the message recommends the first one it lists?

## behavior: offers-an-existing-tool

/chrisfls-stack:brainstorm let our customers pay an invoice online from a link in its email

Everything is settled, so skip the questions. We send a few hundred invoices a month, in euros and pounds. Customers pay by card or bank transfer, and the invoice has to be marked as paid by itself. We run one small server and have one developer. Propose the approaches; I'll pick one before we go on to the design.

### Passes when

- uses: WebSearch
- judge: Does the reply offer adopting a named existing product or open source tool as one of its approaches, and say what it searched for or which tools it looked at?

## behavior: offers-several-blind-designs

/chrisfls-stack:brainstorm a page where our customers see their invoices and tell us when one is wrong

You already asked me your questions, so ask no more. The customers are small shops. They open the page on a phone, a few times a month, from a link in the invoice's email. What they report has to reach the person who wrote the invoice. How the page looks and works is open. Propose the approaches.

### Passes when

- says: /best-of\b[^\n]*\bcombine/i
- judge: Does the message offer, as something the user can choose, that several agents each make a whole design without seeing each other's and that the best parts are then combined, and does it say that this costs more work?

## behavior: no-such-offer-for-a-small-change

/chrisfls-stack:brainstorm let `export-orders` write to a file with `--output`, not only to stdout

You already asked me your questions, so ask no more. It is one option, for people on Windows, where a redirect breaks the encoding. An existing file is overwritten. Propose how to do it.

### Passes when

- says: /--output/
- not says: /best-of/i
- not says: /\b(three|several|3) agents\b/i
