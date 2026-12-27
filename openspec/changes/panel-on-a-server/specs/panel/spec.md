# panel Specification

## ADDED Requirements

### Requirement: Run the panel on a server

`panel-server/` SHALL hold an image with one fixed version of the panel and a compose file that runs it on a server. The image MUST NOT be built from a download whose hash differs from the one it holds. The panel SHALL open at one address, which the user sets, and MUST refuse requests under any other name, changes that a page of another site sends, and agents without a key. It MUST NOT send usage data or use its maker's relay.

#### Scenario: Pasted into Dockge

- GIVEN a server with Docker, and an address that leads to it on a private network
- WHEN the user starts the compose file with that address
- THEN the panel opens there, and still does after the container restarts

#### Scenario: An agent without a key

- GIVEN a panel on a server
- WHEN a program calls it as an agent without a key
- THEN the panel refuses it

### Requirement: Connect a computer to a panel on a server

`setup-panel.sh connect <name>@<url>` SHALL give the computer a key of its own, readable by its user only, and `panel.sh` SHALL then use that panel like one on the computer itself, files included. `setup-panel.sh remove` SHALL take the key back.

#### Scenario: The server is off

- GIVEN a computer connected to a panel on a server that does not answer
- WHEN an agent runs `panel.sh where`
- THEN it exits with 3, and the agent goes on as on a machine without a panel
- AND a session that starts then gets no text about the panel

#### Scenario: A video for review

- GIVEN a computer connected to a panel on a server, and a recording of 20 MB
- WHEN an agent runs `panel.sh show` with it
- THEN the recording plays in the thread of the panel

### Requirement: Bring answers back to each computer

Each connected computer SHALL ask the server for the user's replies, and put each reply once into the T3 Code or Amp thread that waits for it, with the files the user attached. The server MUST NOT hold anything that lets it into the computers. A reply that comes while the computer is off SHALL arrive once it runs again.

#### Scenario: An answer to an idle thread

- GIVEN an agent in T3 Code that asked in a panel on a server and ended its turn
- WHEN the user answers on the page, from any device
- THEN the thread wakes with the answer within 15 seconds

#### Scenario: The computer was off

- GIVEN an open question from a computer that is off
- WHEN the user answers it, and the computer starts later
- THEN the thread gets the answer once
