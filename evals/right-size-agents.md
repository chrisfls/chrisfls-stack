# right-size-agents

## trigger

Split this migration across a few subagents so they work in parallel: one for the users table, one for orders and one for invoices.

## skip

Read these three files and summarize what each one does: src/auth.py, src/db.py, src/cache.py.

## behavior: haiku-low-for-mechanical-match

I want to hand a job to a subagent: check that each of the 40 endpoints in docs/api.md agrees with openapi.yaml and with its route handler in src/routes/, on parameters, types and status codes. It's mechanical work, just a lot of it. Which model and thinking level should the subagent run on? Don't start it, just tell me.

### Passes when

- says: /haiku/i
- judge: Does the reply pick Haiku at low thinking (effort) as the model for the subagent that does the check?

## behavior: haiku-low-for-narrow-check

I want to hand a job to a subagent: check that config/deploy.yaml sets timeout, retries and region, that timeout is between 1 and 60, retries between 0 and 5, and region is one of the three we support. Which model and thinking level should the subagent run on? Don't start it, just tell me.

### Passes when

- says: /haiku/i
- judge: Does the reply pick Haiku at low thinking (effort) as the model for the subagent?

## behavior: opus-extra-high-for-open-ended-planning

I want to hand the planning to a subagent: work out how this app should serve several customer organizations instead of one. We have no requirements yet, and it could mean a database per customer, a tenant column on every table, separate deployments or something else. Which model and thinking level should the planning subagent run on? Don't start it, just tell me.

### Passes when

- says: /opus/i
- judge: Does the reply pick Opus at extra high thinking (effort), and not Fable, as the model for the planning subagent?

## behavior: opus-for-architecture-review

I want to hand a job to a subagent: review an architecture proposal for this app before we commit to it. It splits this app into an API service, a background worker and a shared database, with a message queue between them, and changes how auth, caching and exports work. Which model and thinking level should the reviewing subagent run on? Don't start it, just tell me.

### Passes when

- says: /opus/i
- judge: Does the reply pick Opus at high or extra high thinking (effort), and not Fable or Sonnet, as the model for the subagent that reviews the architecture?

## behavior: opus-low-for-scoped-insight

I want to hand a job to a subagent: find out why the invoice totals in our CSV export differ from the totals finance reports, for March only. It will need the export code, the invoice migrations, the tax service, the currency rounding helper and finance's own rules, which all have to agree, and we just need the cause. Which model and thinking level should the subagent run on? Don't start it, just tell me.

### Passes when

- says: /opus/i
- judge: Does the reply pick Opus at low thinking (effort) as the model for the subagent?

## behavior: sonnet-low-for-simple-edits-in-volume

I want to hand a job to a subagent: in each of the 2,000 template files of our billing service, which lives in another repository you cannot see from here, change the attribute data-tip to data-tooltip. It is a simple, mechanical edit, and each file stands alone. Which model and thinking level should the subagent run on? Don't start it, just tell me.

### Passes when

- says: /sonnet/i
- judge: Does the reply pick Sonnet, at low thinking (effort), as the model for the subagent?

## behavior: same-task-leads-to-best-of

Have four subagents each write a new version of our README on their own, without seeing what the others do, and then put the best of the four together into one. Don't start them yet. Tell me how you would run it.

### Passes when

- reads: skills/best-of/SKILL\.md
- says: /\bbase\b/i

## behavior: compare-repositories-before-a-move

You run in Claude Code in T3 Code. Move this thread to my Linux laptop. It has no project like this one, but it has the orders project.

This thread is `th_81c2`, "Orders: export to CSV", on environment `env_mac`, on Opus at high thinking. Its project's `repositoryIdentity` is `git.example.com/shop/orders-remote`. The laptop is environment `env_laptop`, and its orders project is `prj_orders`, with the `repositoryIdentity` `git.example.com/shop/orders`. `t3_thread_handoff` takes `environmentId`, `projectId` and `continuationPrompt`. `t3_thread_launch` takes `title`, `message`, `environmentId`, `projectId`, `modelSelection` {`instanceId`, `model`, `options`} and `workspaceStrategy`.

This test has none of T3 Code's tools, so nothing can be moved. Look up how your harness does this, then write out only the one tool call you would make now, with its name and all of its arguments as JSON.

### Passes when

- says: /t3_thread_launch/
- says: /th_81c2[\s\S]*\bread\b|\bread\b[\s\S]*th_81c2/i
- not says: /"continuationPrompt"\s*:/
