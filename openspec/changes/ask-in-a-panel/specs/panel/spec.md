# panel Specification

## Purpose

A place beside the chat where an agent asks questions without stopping, sums up its results and shows what there is to review, whichever harness it runs in.

## ADDED Requirements

### Requirement: Set up a panel

`scripts/setup-panel.sh` SHALL install one fixed version of the panel, and MUST refuse a download whose hash differs from the one it holds. It SHALL keep each panel running after a restart of the computer. It MUST NOT let the panel change the settings or instructions of any agent program, update itself, send usage data, or get a key or token from the environment.

#### Scenario: A first install

- GIVEN a Mac without a panel
- WHEN the user runs `setup-panel.sh install personal`
- THEN the panel answers on this computer's own address, and still does after a restart
- AND no settings file of an agent program has changed

#### Scenario: A changed download

- GIVEN a download whose hash differs from the script's
- WHEN the script installs it
- THEN it stops with an error and starts nothing

### Requirement: Open a panel from another device

A panel MUST open only on its own computer, unless the user installs it with an address of that computer. Then it SHALL open at that address too, and every link that agents get SHALL use it. It MUST refuse a request under any other name, a change that a page of another site sends, and the route where agents need no key.

#### Scenario: A laptop on the same private network

- GIVEN a panel installed with the computer's name on a private network
- WHEN the user opens the link of a question on another device of that network
- THEN the question opens there, and its answer reaches the agent

#### Scenario: An agent on another computer

- GIVEN a panel installed with an address
- WHEN a program on another device calls the panel's `/mcp` at that address
- THEN the panel refuses it

#### Scenario: An address of another computer

- GIVEN a name that belongs to another computer
- WHEN the user installs a panel with it
- THEN the script stops with an error and changes no panel

### Requirement: A panel per kind of work

The user SHALL be able to have several panels, each with its own data and address. `scripts/panel.sh` SHALL use the first one whose pattern matches a Git remote of the project, and otherwise the one without a pattern.

#### Scenario: A worktree of a work repository

- GIVEN a panel `work` for remotes that match `github.com[:/]acme/`, and a panel `personal` without a pattern
- WHEN an agent asks a question in a worktree of `acme/app`
- THEN the question appears in `work` and not in `personal`

### Requirement: Optional, and free without a panel

The plugin MUST NOT add any text about the panel to a session, unless a panel takes the session's project. Then the session context SHALL name the `panel` skill in one line. No skill that an agent loads without a panel SHALL mention the panel.

#### Scenario: No panel

- GIVEN a computer without a panel, or a project that no panel takes
- WHEN a session starts, with or without `chrisfls-mode`
- THEN its context is the same as before this change

#### Scenario: A project with a panel

- GIVEN a panel that takes the project
- WHEN a session starts there in Claude Code, Codex or Antigravity
- THEN one line of its context names the panel's address and the `panel` skill

### Requirement: Ask a question once

`panel.sh ask <name>` SHALL post a question and return at once. For a name the thread already used, it SHALL post nothing and print the open question or its answer. Before a new name in a thread that has asked before, it SHALL first print the earlier questions with their answers and post nothing, until the agent confirms that the question is new.

#### Scenario: Asking again after a subagent reports

- GIVEN a thread with the open question `retries`
- WHEN the agent runs `panel.sh ask retry-count` after a subagent's report
- THEN the panel gets no second question
- AND the agent reads that `retries` is open

### Requirement: One summary per thread

`panel.sh` SHALL keep one summary per thread, which shows the results since the user last wrote first: the outcome, then what changed, was found, failed and comes next. It SHALL show pictures, videos and pages that the agent names, in the same thread of the panel.

#### Scenario: A long turn

- GIVEN a user who asked for a fix, and an agent that recorded two changes, a failure and an outcome
- WHEN the user opens the thread in the panel
- THEN the summary shows the outcome first, then the changes and the failure under the user's request

### Requirement: Send forgotten questions to the panel

When a turn ends with a question in the agent's last message, on a machine with a panel, the Stop hook SHALL send the agent back once, with the command that asks it in the panel. It SHALL leave alone a message with a `⚠️ Your approval` heading.

#### Scenario: A question at the end of a reply

- GIVEN a machine with a panel, and a last message that ends with "Which colour should it be?"
- WHEN the turn ends
- THEN the agent is sent back once, and its next last message ends the turn whatever it holds

#### Scenario: No panel

- GIVEN a machine without a panel
- WHEN a turn ends with a question
- THEN the hook does nothing
