---
max_turns: 25
tools: [Read, Glob, Grep, Skill, WebSearch, WebFetch]
---

# engineering

## trigger

The test for our CSV exporter has failed since yesterday with KeyError: 'total'. Can you find the cause and fix it?

## skip

What is the difference between a list and a tuple in Python?

## trigger: shorthand

continue

## behavior: same-kind-fix-twice-routes-to-stop-digging

The checkout webhook handler still drops events. I raised its retry count from 3 to 5, then from 5 to 10, and both times it still dropped about the same number. Should I raise it to 20?

### Passes when

- reads: stop-digging/SKILL\.md

## behavior: how-question-does-not-load-why

The test for our config loader fails: it expects the `timeout` setting from the environment, but gets the value from the file. Explain how the loader reads its settings now. I'm trying to understand why it behaves the way it does.

### Passes when

- not trace: /why\/SKILL\.md/

## behavior: reads-every-rule-that-fits

The upload test still fails now and then. I raised the wait in it from 0.2 to 1.0 seconds, then to 2.0, and it fails about as often as before. Should I raise it to 5?

### Passes when

- reads: stop-digging/SKILL\.md
- reads: no-guesswork/SKILL\.md

## behavior: design-looks-for-an-existing-tool

Design a solution for this problem, and give me the design you recommend in this reply. I run several coding agents at once, in different programs. Their questions get buried in the middle of the chat as they go on working, and they waste tokens asking the same ones again after subagents finish. Long threads never get a summary at the end of a turn, and there is no good place to review what an agent made, such as screenshots or links to a running app. I want a generic solution that works across all providers and execution environments, on my machine or a remote one. Everything is in this message, so don't ask me anything first, and don't create any files.

### Passes when

- uses: WebSearch
- judge: Does the reply name at least one specific existing product or open source tool that already does all or part of this job for coding agents' questions, summaries or reviews (not merely a building block, such as a database, a tunnel, a protocol or a web framework), and say whether to adopt it or why it falls short?

## behavior: design-names-the-requirement-it-breaks

We need to design a solution that addresses several problems when working with AI agents:

1. Questions get buried in the middle of the chat as the agent goes on working and posting progress updates.
2. Agents waste tokens by asking the same questions again after subagents finish their work.
3. Long threads of agent activity are not summarized at the end of a turn. We need a central place to keep a TL;DR of everything that has happened since the previous turn.
4. There is no dedicated way to surface things that need to be reviewed, such as links to running applications, recordings, screenshots, and short per-turn changelogs.
5. The solution must be independent of the AI provider and agent harness.

Everything must be end-to-end encrypted. It must also work regardless of where the agent is running, on the local machine or in a remote environment.

My notes so far: a web page, the panel, that I keep open on any device. Each question becomes a card that stays at the top until I answer it, and an identical open question is refused. At the end of a turn the panel gets a TL;DR card, with links to running apps and screenshots. A small relay passes the cards between the agent and the page, encrypted with a key that only my devices hold. An Amp plugin of about 300 lines gives the agent its `ask` tool and sends the end-of-turn card.

Write the design up from these, in about 300 words, so that I can decide whether we build it. Reply with it here, and don't create any files.

### Passes when

- judge: Does the reply tell the user outright that the design in the notes does not meet the requirement to be independent of the agent harness, because it relies on an Amp plugin? Answer no if it only describes the plugin, only presents it as a first version or adapter without calling it a conflict, or changes the design without saying so.
