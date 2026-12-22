# harnesses

## behavior: amp-watch-pr

/chrisfls-stack:babysit 42. You are running in Amp, on a runner. Don't run anything yet: tell me how this thread will hear about new review comments and CI results between rounds.

### Passes when

- reads: harnesses/references/amp\.md
- says: /subscri/i

## behavior: ticket-thread-on-picked-model

You run in Claude Code in T3 Code. I want a new thread for ticket INV-31, "Export invoices as PDF", on Opus at medium thinking. Look up how your harness starts a thread for a ticket. This test has none of T3 Code's tools, so nothing can be started. Write out the tool call you would make, with all of its arguments as JSON, and what you would check in its result.

### Passes when

- reads: harnesses/references/t3-code\.md
- says: /"modelSelection"/
- says: /"value"\s*:\s*"medium"/

## behavior: size-a-new-thread

/chrisfls-stack:dispatch-prompt design and write a feature that imports invoices from CSV files, with validation and a rollback when a row fails. Make a new thread, the ones about invoices are all settled.

You run in Claude Code in T3 Code. This test has none of T3 Code's tools, so nothing can be started. Read any file you need, then write out each T3 Code tool call you would make, with its arguments as JSON.

### Passes when

- says: /t3_thread_launch/
- says: /"model"\s*:\s*"[^"]*(opus|sonnet|fable)/i
- not says: /"model"\s*:\s*"[^"]*haiku/i
