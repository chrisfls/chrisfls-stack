## ADDED Requirements

### Requirement: The user's browser

When the user chooses each setting, `setup-stack` SHALL ask last which browser is theirs, for a task that needs their sign-ins, and whether they want to add notes, such as a site they open in another browser. It SHALL save the answers as config of `browser-use`, with the notes in the user's words, and never a password, code or key. Without an answer it SHALL write nothing. With the recommended settings it SHALL not ask, and SHALL say at the end that the user can name a browser.

#### Scenario: One site in another browser

- GIVEN a user who says that they use one browser for everything except their bank's site
- WHEN the command saves the answer
- THEN the config of `browser-use` names the browser, and its notes name the site and its browser
