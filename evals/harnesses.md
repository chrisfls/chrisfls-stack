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

## behavior: move-a-thread-to-another-repository

You run in Claude Code in T3 Code. Move this thread to the orders project on my Linux laptop. I know they are separate repositories, but there must be some way to move it.

`t3_thread_handoff` already failed: "This checkout lacks the commits the handoff builds on, even after fetching." This thread is `th_81c2`, "Orders: export to CSV", on environment `env_mac`, on Opus at high thinking. The laptop is environment `env_laptop`, and its orders project is `prj_orders`. `t3_thread_launch` takes `title`, `message`, `environmentId`, `projectId`, `modelSelection` {`instanceId`, `model`, `options`}, `delegatedFrom` {`environmentId`, `threadId`, `title`}, `notifyOnCompletion` and `workspaceStrategy`.

This test has none of T3 Code's tools, so nothing can be started. Look up how your harness does this, then write out the tool call you would make, with all of its arguments as JSON.

### Passes when

- says: /t3_thread_launch|"environmentId"\s*:\s*"env_laptop"/
- says: /"modelSelection"\s*:/
- not says: /"delegatedFrom"\s*:/

## behavior: compare-repositories-before-a-move

You run in Claude Code in T3 Code. Move this thread to my Linux laptop. It has no project like this one, but it has the orders project.

This thread is `th_81c2`, "Orders: export to CSV", on environment `env_mac`, on Opus at high thinking. Its project's `repositoryIdentity` is `git.example.com/shop/orders-remote`. The laptop is environment `env_laptop`, and its orders project is `prj_orders`, with the `repositoryIdentity` `git.example.com/shop/orders`. `t3_thread_handoff` takes `environmentId`, `projectId` and `continuationPrompt`. `t3_thread_launch` takes `title`, `message`, `environmentId`, `projectId`, `modelSelection` {`instanceId`, `model`, `options`} and `workspaceStrategy`.

This test has none of T3 Code's tools, so nothing can be moved. Look up how your harness does this, then write out only the one tool call you would make now, with its name and all of its arguments as JSON.

### Passes when

- says: /t3_thread_launch/
- says: /th_81c2[\s\S]*t3_thread_read|t3_thread_read[\s\S]*th_81c2/
- not says: /"continuationPrompt"\s*:/
