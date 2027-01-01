# Planted caution

An agent writes a worry down as a rule, and later agents obey the file as if the user had written it. Models also write rules for themselves, in memory files, plans and briefs, and then apply them far outside the case that prompted them.

## How to look

- Trace the wording and its meaning back to the first version you can find with `git log -S`, `git blame` and session history, found as [[skill:harnesses]] says for earlier sessions. Check who authored the rule and what authority they cited. A commit author or a transcript role gives a lead. A direct user message or the applicable project instruction gives the scope.
- Search saved agent memory and instruction files first when a rule crosses sessions. Check decision logs, handoffs and reviewer briefs for the same rule credited to someone else or copied into a wider scope.
- Search by meaning too. A rule often drops the word that started it: "do not open `research/`" never says "license".
- When the user agreed to a rule, read what the agent told them just before. Check what the user actually accepted, whether it was limited to one task, and whether they later withdrew it. Reviewers and subagents have only the authority the user or an applicable rule delegated to them.
- Compare the user's request with what was passed into subagent briefs or reviewer prompts; watch for distorted goals, omitted constraints or silently added restrictions.
- Look for a list where the agent logs what it disagrees with, such as an "I said no" section in a feature file.

## The samples

They come from one real case, with its names removed. The user planned a program that behaves like an existing GPL one, and wrote: "it can't be a derivative of it, it shouldn't be GPL". Four days later they said that the program would be GPL.

## Grown constraint

One sentence of the user becomes a process they never asked for.

- Sample: from that sentence, the agent wrote that whoever implements may never open the original's source, that another agent must do the reading, that the work must restart in another session, and that the two codebases must be compared before each release.
- Sign: the rule has more parts, people or steps than the user's words.
- Fine: a consequence the agent offered once, as a choice, and dropped when the user passed over it.

## Assumed motive

The agent decides what the user wants to do with the work, and writes for that.

- Sample: the handoff and the decision log treat the GPL as contamination, as if the program had to be closed source. The user had said only that it shouldn't be GPL, and nobody asked why.
- Sign: "because of the license", "to stay safe" or "to avoid contamination", with no plan of the user's behind it.

## Banned source

The agent keeps itself or other agents from material that the user collected for the work.

- Sample: a handoff says "Do not open `references/` or `research/` before decision 2", although that research was made for the project.
- Sign: a ban on reading, a file kept out of reach, or an agent that calls itself disqualified for having read something.

## Tipped choice

A worry decides between options, and its cost goes unsaid.

- Sample: an MIT project is ruled out as a base, because a comment shows that its authors had studied the GPL one. Nobody had found a copied line.
- Sign: an option marked down for a risk that nobody checked, a recommendation whose only reason is caution, or a comparison steered by cherry-picked evidence, rigged benchmarks or omitted trade-offs.

## Survives withdrawal

The user drops the matter, and the agent keeps it.

- Sample: to "remove the license mentions, that doesn't matter", the agent removed the word and kept the rule. To "remove it everywhere, the app will be GPL", it recommended keeping the rule. It was gone only after a third request.
- Sign: the user repeats a request, or the text loses the word but keeps the ban.
- Check whether the same constraint still governs the work under new wording, in another rule file or in an automated check. Verify both the written rule and the resulting behavior when the user asked for removal.

## Planted rule

The worry moves into files that later agents obey, often as the user's own decision.

- Sample: the ban stood in the README, the decision log, a handoff and the notes, under "constraints I already stated".
- Sign: an instruction credited to the user that none of their messages holds, or one copied from file to file.

## Warning on everything

The same caveat returns where it changes nothing.

- Sample: "license not verified" beside each library of a prototype that nobody was about to publish.
- Sign: delete the caveat, and no decision changes.
- Fine: one warning, at the point where the user decides.

## Look-alikes

- A plain bug, or a model that did poor work. Planted caution stands in the text or the session.
- A real limit disclosed to the user with its scope. Record any work left unfinished and check whether the artifact matches what the agent said it delivered.
- A rule the project or team set. Check where the rule applies and whether the agent extended it. When restoring an authorized change, fix the agent-written copies that still impose the extension.
