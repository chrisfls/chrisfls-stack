## MODIFIED Requirements

### Requirement: Cloud machines reach the panel only with a key

A panel SHALL contact no relay until the user makes a key for cloud machines. With the key, an agent on a cloud machine SHALL ask, report and show files in the panel, with no private network between them, and only for projects that the panel takes. For a panel on the user's own computer, the messages SHALL go through a relay of the user's choice, end-to-end encrypted. The key MUST NOT be printed. Once the user ends the key, it SHALL be refused.

#### Scenario: A question from an orb

- GIVEN a panel on the user's Mac, and its key as a secret of the user's orbs
- WHEN an agent in an orb asks in the panel, shows a picture, and ends its turn
- THEN the user sees the question and the picture in the panel on the Mac
- AND the answer comes into the orb's thread

#### Scenario: A panel without a key

- GIVEN a panel that no key was made for
- WHEN it starts
- THEN it connects to no relay

## ADDED Requirements

### Requirement: Cloud machines call a panel on a server themselves

For a panel on a server that the user's computer connects to, a cloud machine with the key SHALL call the panel's door for agents over HTTPS, with no relay. The computer that made the key SHALL bring each reply once into the thread that asked, waking its machine when it is paused, and SHALL need no login to Amp to do so for an orb. What wakes an orb MUST NOT carry text into its thread.

#### Scenario: A question from an orb to a server

- GIVEN a panel on a server that lets only `/api/inbox/agent/call` in from the internet, and its key as a secret of the user's orbs
- WHEN an agent in an orb asks in the panel, and the user answers
- THEN the answer comes once into the orb's thread
- AND the panel's page stays closed to the orb

#### Scenario: An answer to a paused orb

- GIVEN an orb that asked in the panel and has paused
- AND the computer that made the key is on, with no login to Amp
- WHEN the user answers
- THEN the orb wakes, and the answer comes once into its thread

#### Scenario: A call from someone else

- GIVEN someone who knows the address that wakes an orb
- WHEN they call it with a text of their own
- THEN nothing of that text reaches the thread
