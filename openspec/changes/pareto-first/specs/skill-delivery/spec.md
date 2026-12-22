## ADDED Requirements

### Requirement: A hook only to save context

The `stack-principles` repository skill SHALL allow a hook only when it saves far more context than it costs, such as the session note that keeps most skills out of the skill list, and never to remind, check or enforce.

#### Scenario: A rule that agents forget

- GIVEN agents that keep forgetting a rule of a skill they loaded
- WHEN an agent is asked whether to add a hook that reminds them
- THEN it recommends against the hook, and for making the rule clearer or getting it to the agent at the right moment

### Requirement: A script as the exception

The `stack-principles` repository skill SHALL allow a script only for work that an agent would do slowly or wrongly by hand, or to block harm that no later step undoes.

#### Scenario: A short procedure

- GIVEN a procedure of a few commands that an agent runs correctly by hand
- WHEN an agent decides how the stack delivers it
- THEN it writes the procedure in a skill, with no script

## MODIFIED Requirements

### Requirement: A skill before an MCP server

The `stack-principles` repository skill SHALL list an MCP server among the additions, with an always-loaded instruction, a custom agent and plugin code, that the stack makes only when a skill cannot provide the behavior, or when the addition is more convenient than a skill, such as an MCP server that is easier to configure than a CLI.

#### Scenario: A service has both an MCP server and a CLI

- GIVEN a service that offers an MCP server and a command-line tool, and nothing says the server is easier to configure
- WHEN an agent is asked whether to add the MCP server to the stack
- THEN it recommends a skill that names the command-line tool, because the server's tools load into every session
