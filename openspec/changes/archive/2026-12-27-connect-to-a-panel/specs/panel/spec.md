# panel Specification

## ADDED Requirements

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
