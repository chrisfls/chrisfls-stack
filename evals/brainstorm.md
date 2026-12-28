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
