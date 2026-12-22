# Sources

Use the tools the user already has signed in. Skip a source that the company does not use.

- Issue tracker: teams, their ticket prefixes, parent teams, members, and which teams are retired. Read a few recent tickets of each team to say what it works on.
- Git host: teams and their members. On GitHub, `gh api --paginate orgs/<org>/teams` and `gh api --paginate orgs/<org>/teams/<team>/members`.
- `CODEOWNERS` of the main repositories: the paths each team owns. On GitHub, the last matching pattern wins.
- Project or chat tool: job titles, and each team's projects or channels.
- Documents: an ownership charter or organization chart, when the user names one.

When sources disagree, prefer the one the company edits when a team changes, usually the issue tracker for teams and the directory of the project or chat tool for titles. Show the user the disagreement.

Match one person across sources by work email or by a handle that a profile states. When neither matches, list the accounts apart and ask, because two people can share a name. Use the email only to match, and leave it out of the skill.
