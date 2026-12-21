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
