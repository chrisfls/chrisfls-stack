## Why

Agents act on a guess, or ask the user for an example, when a request leaves out what prompted it. The case is often one search away.

- The maintainer asked an agent to make a skill support links. The agent guessed what that meant, then advised closing its own pull request, and asked for an example. The session that had failed was less than an hour older than the request.
- In a code repository, the maintainer said that a rule was raising warnings "for some reason". The agent searched the files and local reports, found nothing, and asked for a real occurrence. It was in a pull request comment, which took a minute to find once the maintainer said where to look.

`check-dont-ask` said to find a fact in "the code, the design, the data, the logs and the history". Agents read that as the repository: in 24 runs of two vague requests, none opened a pull request.

Telling them where to look was not enough. A first version of this change named the places and gave the `gh` command. It passed 21 of 24 runs in the tests' small repository, and 17 of 120 in one as full as a real one. That command prints 105 KB in this repository, and the agent's Bash tool shows 2 KB of an output that long. No run opened a past session. The maintainer's own request, replayed on the repository and sessions of that minute, never found its case in 20 runs.

The version after that searched for a case unless the request left nothing to decide. That was too often, and in the wrong place. A request that spelled out an option to add still ran the search in 5 of 6 runs, and a question about a past decision ran it in 16 of 18, though the answer was in the notes. In a sample of the maintainer's real requests where the agent had searched, past sessions changed the outcome for 11 of 15 complaints and 4 of 10 vague changes, and for none of the 5 that came with a link. The notes changed it for 20 of 54.

## What changes

- `scripts/find-case.sh <word>...` prints the comments people wrote on the repository's pull requests and issues, and what the user typed in past sessions, as short snippets: the newest first, then the best matches.
- `check-dont-ask` opens with "Look before you ask", which picks one of three. For a complaint, or a change asked for in general words, the agent runs that script. For work that rests on an earlier decision, it searches only the user's notes, or the repository's pull requests when no skill searches notes. For a request that spells out the change, picks an option, links to its subject or asks what code does, it searches nothing.
- The script opens its output with what to do next: open the plan with the case found, and search the notes and tickets when none fits. Only an agent that searches pays for those lines. Without the first, agents saw the case in 21 of 24 runs of the maintainer's request and used it in 13.
- `chrisfls-mode` has the agent start each task by choosing its search, before it reads the code, and says itself that a complaint, or a change asked for in general words, needs its case and not the notes. The agent picks a search before it has read `check-dont-ask`. With no such line, 56 of 128 runs of eight vague requests found the case. With one that only named the choice, 51 of 64 did, and with this one, 64 of 64.
- `writing-skills` says, in a file that only a change to a skill reads, to find the failure in the user's past sessions first, and to replay it as the change test. At the top of `skill-content.md`, which every use reads, the same rule made agents who wrote a new skill explain its concepts less often: 39 of 84 runs, against 32 of 48 on `master`.
- `harnesses` names the script where it says how to find past sessions, and says that T3 Code's search skips archived threads.
- The tests' repository is as full as a real one: long comments of a bot, issues, and ten past sessions. Its stand-in for `gh` lists issues and the newest comments, and returns empty lists where `gh` does.

## Impact

- What the choice changes, on Haiku at low effort, against searching unless nothing is left to decide:

  | Requests | Before | Now |
  |---|---|---|
  | Eight with a hidden case: the agent finds it | 51 of 52 | 64 of 64 |
  | Four on a past decision: the answer is right | 20 of 26 | 32 of 32 |
  | Four on a past decision: a case search nobody needs | 19 of 26 | 3 of 32 |
  | Nine that need no search: a case search nobody needs | 13 of 60 | 1 of 72 |

- Six of the requests were written after the wording: two with a hidden case, one on a past decision and three that need no search. They score like the others.
- Six requests that need no search take about 36 seconds instead of 54.
- What the script changes, before the choice of three: the first version, which only named the places, found the case in 18 of 156 runs of eight vague requests in a repository as full as a real one, and the script in 90 of 96. The maintainer's own request, on the repository and sessions of that minute, went from 0 of 12 to 19 of 24.
- A vague request costs one search before the first plan. The script takes about 9 seconds with a thousand sessions and a busy repository.
- The script reads the transcripts of Claude Code and Codex. For Amp, OpenCode and Antigravity, `harnesses` says how to search.
- It reads only the sessions of the current repository, so that work and personal projects do not mix. `--all` reads every project.
- With chrisfls mode off, the rule applies only once the agent loads `check-dont-ask`, whose description is unchanged.
- This change adds nothing to the session note. A sentence there, with no other change, brought 1 of 24 runs to the case.
- Other lines of `check-dont-ask` and `writing-skills` are shorter, with the same meaning, to make room.
