## MODIFIED Requirements

### Requirement: Optional, and free without a panel

The plugin MUST NOT add any text about the panel to a session, unless a panel takes the session's project. Then the session context SHALL name the `panel` skill in one line. No skill that an agent loads without a panel SHALL mention the panel.

#### Scenario: No panel

- GIVEN a computer without a panel, or a project that no panel takes
- WHEN a session starts, whatever the user chose in `setup-stack`
- THEN its context is the same as before this change

#### Scenario: A project with a panel

- GIVEN a panel that takes the project
- WHEN a session starts there in Claude Code, Codex or Antigravity
- THEN one line of its context names the panel's address and the `panel` skill
