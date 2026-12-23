## Why

Agents act on a guess, or ask the user for an example, when a request leaves out what prompted it. The case is often one search away.

- The maintainer asked an agent to make a skill support links. The agent guessed what that meant, then advised closing its own pull request, and asked for an example. The session that had failed was less than an hour older than the request.
- In a code repository, the maintainer said that a rule was raising warnings "for some reason". The agent searched the files and local reports, found nothing, and asked for a real occurrence. It was in a pull request comment, which took a minute to find once the maintainer said where to look.

`check-dont-ask` said to find a fact in "the code, the design, the data, the logs and the history". Agents read that as the repository: in 24 runs of two vague requests, none opened a pull request.

Telling them where to look was not enough. A first version of this change named the places and gave the `gh` command. It passed 21 of 24 runs in the tests' small repository, and 17 of 120 in one as full as a real one. That command prints 105 KB in this repository, and the agent's Bash tool shows 2 KB of an output that long. No run opened a past session. The maintainer's own request, replayed on the repository and sessions of that minute, never found its case in 20 runs.

## What changes

- `scripts/find-case.sh <word>...` prints the comments people wrote on the repository's pull requests and issues, and what the user typed in past sessions, as short snippets: the newest first, then the best matches.
- `check-dont-ask` opens with "Look before you ask": unless a request leaves nothing to decide, run that script before planning, guessing, asking or advising against it, and open the plan with the case found. Without that last part, agents saw the case in 21 of 24 runs of the maintainer's request and used it in 13.
- `chrisfls-mode` has the agent start each task with that section, before it reads the code. Without this line, one of the two requests found its case in only 3 of 12 runs.
- `writing-skills` says, in a file that only a change to a skill reads, to find the failure in the user's past sessions first, and to replay it as the change test. At the top of `skill-content.md`, which every use reads, the same rule made agents who wrote a new skill explain its concepts less often: 39 of 84 runs, against 32 of 48 on `master`.
- `harnesses` names the script where it says how to find past sessions, and says that T3 Code's search skips archived threads.
- The tests' repository is as full as a real one: long comments of a bot, issues, and ten past sessions. Its stand-in for `gh` lists issues and the newest comments, and returns empty lists where `gh` does.

## Impact

- On Haiku at low effort, in how many runs the agent's answer named the case:

  | Requests | Before | First version | This version |
  |---|---|---|---|
  | Five vague ones, in a repository as full as a real one | not run | 17 of 120 | 58 of 60 |
  | Three more, which no wording was written for | not run | 1 of 36 | 32 of 36 |
  | The maintainer's own, on the repository and sessions of that minute | 0 of 12 | 0 of 12 | 19 of 24 |

- Five complete requests still get a good answer in 60 of 60 runs.
- A vague request costs one search before the first plan. The script takes about 9 seconds with a thousand sessions and a busy repository.
- The script reads the transcripts of Claude Code and Codex. For Amp, OpenCode and Antigravity, `harnesses` says how to search.
- It reads only the sessions of the current repository, so that work and personal projects do not mix. `--all` reads every project.
- With chrisfls mode off, the rule applies only once the agent loads `check-dont-ask`, whose description is unchanged.
- The session note stays as it is. A sentence there, with no other change, brought 1 of 24 runs to the case.
- Other lines of `check-dont-ask` and `writing-skills` are shorter, with the same meaning, to make room.
