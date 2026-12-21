# Design

## A repository skill here

A layer plugin could write the procedure as its own repository skill. Each layer plugin would then write it again, and the copies would drift. Here, `link-repository-skills.sh` gives it to every layer plugin that vendors this plugin, a layer plugin on another one included, which is where the work starts.

It is not a step of `stack-principles`, which is reference content that loads for every decision about what to add or where it goes. Upstreaming a skill is a procedure that few of those decisions need, with its own deliverables and checks, and a repository skill loads only when the work comes up.

## A term list and a grep for the leak check

`AGENTS.md` already says to read the staged diff before each commit. A reread misses a name that looks generic, such as a host or a time window. The agent separates the source skill's data from its method anyway, to decide what to split, so listing the data's terms costs little, and a grep for them checks every file and message the same way. The list stays outside both repositories: this plugin must never hold the layer plugin's data, and the layer plugin already holds it.

A trial run of the check matched a field name of an outside API. The skill therefore says to read each match instead of failing on any.

Words such as "layer plugin" or "override" are no sign of a source, since this plugin uses them for its own features. The skill searches instead for words that tell where a method came from.

## Split or generator

A split ships the method and leaves the data where it was. It fits when the data is small, the same for every user of the layer plugin, and slow to change. A generator ships no data at all, and each user builds their own from their own sources. It costs more, since it needs access to those sources and must leave out what a user should not keep, so it fits only when the data is most of the skill, differs per user or goes stale.
