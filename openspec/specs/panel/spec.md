# panel Specification

## Purpose

A place beside the chat where an agent asks questions without stopping, sums up its results and shows what there is to review, whichever harness it runs in.

## Requirements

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
- WHEN a session starts, whatever the user chose in `setup-stack`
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

When a turn ends with a question in the agent's last message, on a machine with a panel, the Stop hook SHALL send the agent back once, with the command that asks it in the panel. It SHALL tell the agent to hold a question whose answer changes nothing under way instead. It SHALL tell the agent to write its whole reply again without the question, because the user reads only the last message. It SHALL leave alone a message with a `⚠️ Your approval` heading.

#### Scenario: A question at the end of a reply

- GIVEN a machine with a panel, and a last message that ends with "Which colour should it be?"
- WHEN the turn ends
- THEN the agent is sent back once, and its next last message ends the turn whatever it holds

#### Scenario: A question that can wait

- GIVEN a machine with a panel, a subagent that is still working, and a last message that asks which release finished work ships in
- WHEN the hook sends the agent back
- THEN the agent holds the question and names its title, and the panel does not get it

#### Scenario: No panel

- GIVEN a machine without a panel
- WHEN a turn ends with a question
- THEN the hook names no panel, and does only what `open-questions` says about a question left in the chat

### Requirement: Connect a computer to a panel on another one

`setup-panel.sh connect <name>@<url>` SHALL give the computer a key of its own, readable by its user only, and `panel.sh` SHALL then use that panel like one on the computer itself, files included. A panel that `setup-panel.sh install` set up with an address SHALL take such computers with nothing more to install, and MUST refuse an agent's call without a key. `setup-panel.sh remove` SHALL take the key back.

#### Scenario: A panel that runs natively on a Mac

- GIVEN a panel installed on a Mac with its address on a private network
- WHEN the user connects a Linux computer to that address, and an agent there asks a question
- THEN the question opens in the panel on the Mac

#### Scenario: An agent without a key

- GIVEN a panel installed with an address
- WHEN a program on another computer calls it as an agent without a key
- THEN the panel refuses it

#### Scenario: The panel's computer is off

- GIVEN a computer connected to a panel that does not answer
- WHEN an agent runs `panel.sh where`
- THEN it exits with 3, and the agent goes on as on a machine without a panel
- AND a session that starts then gets no text about the panel

#### Scenario: A video for review

- GIVEN a computer connected to a panel on another one, and a recording of 20 MB
- WHEN an agent runs `panel.sh show` with it
- THEN the recording plays in the thread of the panel

### Requirement: Bring answers back to each computer

Each connected computer SHALL ask the panel for the user's replies, and put each reply once into the T3 Code or Amp thread that waits for it, with the files the user attached. The panel's computer MUST NOT hold anything that lets it into the others. A reply that comes while the computer is off SHALL arrive once it runs again.

#### Scenario: An answer to an idle thread

- GIVEN an agent in T3 Code that asked in a panel on another computer and ended its turn
- WHEN the user answers on the page, from any device
- THEN the thread wakes with the answer within 15 seconds

#### Scenario: The computer was off

- GIVEN an open question from a computer that is off
- WHEN the user answers it, and the computer starts later
- THEN the thread gets the answer once

### Requirement: Take a question back from the panel

`panel.sh withdraw <name>` SHALL close an open question of the thread, so that nobody can answer it in the panel any more, show the reason there, and print the whole question for the agent to ask elsewhere. It MUST NOT withdraw a question that the user answered, or one where the user picked a choice and has not sent it, and SHALL print its state instead. `panel.sh open` SHALL NOT report a picked choice as an answer. When nothing else can go on, in a harness with a question tool, the agent SHALL withdraw the questions still open in the panel and ask them with that tool.

#### Scenario: Only the question is left

- GIVEN a question open in the panel, a harness with a question tool, and no other work that can go on
- WHEN the agent goes on
- THEN it withdraws the question and asks it with the question tool
- AND the panel takes no answer to it

#### Scenario: A choice picked but not sent

- GIVEN a question in the panel where the user picked a choice and has not sent it
- WHEN the agent runs `panel.sh withdraw` for it
- THEN the question stays in the panel with the user's choice
- AND the agent reads that the user still has to send it
