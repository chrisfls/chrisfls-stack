# Design

## A repository skill, not a step of stack-principles

`stack-principles` is reference content that loads for every decision about what to add or where it goes. Upstreaming is a procedure that few of those decisions need, with its own deliverables and checks. Putting it there would make every load of `stack-principles` read it. A repository skill loads only when the work comes up, and `link-repository-skills.sh` already gives it to every layer plugin that vendors this plugin, which is where the work starts.

## A term list and a grep for the leak check

`AGENTS.md` already says to read the staged diff before each commit. A reread misses a name that looks generic, such as a host or a time window. The agent separates the source skill's data from its method anyway, to decide what to split, so listing the data's terms costs little, and a grep for them checks every file and message the same way. The list stays outside this repository, because it holds the layer plugin's data.

A trial run of the check matched a field name of an outside API. The skill therefore says to read each match instead of failing on any.

## Split or generator

A split ships the method and leaves the data where it was. It fits when the data is small, the same for every user of the layer plugin, and slow to change. A generator ships no data at all, and each user builds their own from their own sources. It costs more, since it needs access to those sources and must leave out what a user should not keep, so it fits only when the data is most of the skill, differs per user or goes stale.
