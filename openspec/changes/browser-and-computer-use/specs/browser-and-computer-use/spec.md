## Purpose

Which browser an agent uses for a page, and how it uses the user's own browser and desktop.

## ADDED Requirements

### Requirement: The user's own browser when the task needs it

The `browser-use` skill SHALL tell the agent to use a browser of its own for each page that opens there, and the user's own browser when a page or a command's sign-in needs the user's session, or a site blocks or breaks in an automated browser. The agent SHALL offer the user's browser before it hands the step to the user or says that it can't do it, and SHALL act there only once the user agreed or asked for it.

#### Scenario: A command's login opens in the browser

- GIVEN a command whose login expired and opened a page in the user's browser
- AND a tool that can act in any window
- WHEN the agent reports it
- THEN it offers to finish the login in the user's browser, and does not only ask the user to log in

#### Scenario: A page that needs no session

- GIVEN a public page to read
- WHEN the agent opens it
- THEN it uses its own browser, and leaves the user's alone

### Requirement: The browser that the user names

`browser-use` SHALL take config that names the user's browser, and notes about it, such as a site that the user opens in another browser. Without it, or when that browser is not on the computer, the user's browser SHALL be the computer's default browser.

#### Scenario: A site in another browser

- GIVEN a user whose browser is Vivaldi, with a note that the hosting console is in Opera
- WHEN a task needs that console
- THEN the agent opens it in Opera

### Requirement: Attach to the user's browser and undo it

The skill SHALL tell the agent that it can attach a browser tool to the user's running browser by turning on the browser's remote debugging switch and accepting its dialog with a desktop tool, after one yes of the user for both. The agent SHALL check that it reached the user's browser, and SHALL turn the switch off at the end unless it was on before. It SHALL NOT restart the user's browser with a debugging port.

#### Scenario: Many pages

- GIVEN a user who agreed to the use of their Chrome, and 80 pages to read there
- WHEN the agent plans the work
- THEN it attaches a browser tool through the switch and the dialog, and turns the switch off when done

### Requirement: Limits of a desktop tool

The `computer-use` skill SHALL tell the agent to act on the one window it needs, to consider a locked screen when no window can be read, and to leave unlocking and system permissions to the user.

#### Scenario: A locked screen

- GIVEN a desktop tool that could read windows a minute ago
- WHEN it can read none of them
- THEN the agent asks the user to unlock the screen, and goes on with the work that needs no window
