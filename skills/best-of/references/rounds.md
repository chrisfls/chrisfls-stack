# Rounds

The number before the x is the agents in each round, and the number after it is the rounds. The call approves the cost of all of them:

- `best-of 3x5 <task>`: three agents in each of five rounds, 15 in all.
- `best-of x3 <task>`: the default agents in each of three rounds: two to do something, 6 in all, or three to improve or explore, 9 in all.
- `best-of 4 <task>`, without an x: four agents in one round, 4 in all.

## Rules

- Before the first round, say how many agents run in total, such as "three agents in each of five rounds, 15 in all".
- Run each round as the skill says, with new agents, judging and combining included. The next round's brief gives its result as the earlier result to start from, and says that the agents may change any of it. With three or more agents, one of them is a free agent, as `references/improve-and-explore.md` says, unless the user wants all to start from the last result.
- Make the material harder each round, such as more data, rarer cases or a longer period of use. It finds more than extra agents do.
- The result that a round started from competes in it too. Run the round's checks on it, with the harder material.
- When a round's result is no better than the one it started from, keep the earlier one, stop there, and say why. Otherwise go on to the next round without asking.
- When the criteria and checks leave a choice open between rounds, take the option you recommend, and list it in the final report.
- Keep each round's results and decisions in a folder of its own.
- Report once, after the last round: what each round started from, what it changed and why, and which round the final result comes from.
