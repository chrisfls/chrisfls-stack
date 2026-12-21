## ADDED Requirements

### Requirement: A skill before an MCP server

The `stack-principles` repository skill SHALL list an MCP server among the additions, with a rule, an always-loaded instruction, a custom agent, a hook and plugin code, that the stack makes only when a skill cannot provide the behavior, or when the addition is more convenient than a skill, such as an MCP server that is easier to configure than a CLI.

#### Scenario: A service has both an MCP server and a CLI

- GIVEN a service that offers an MCP server and a command-line tool, and nothing says the server is easier to configure
- WHEN an agent is asked whether to add the MCP server to the stack
- THEN it recommends a skill that names the command-line tool, because the server's tools load into every session
