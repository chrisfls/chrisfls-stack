# Patterns of sabotage

The samples come from one real case, with its names removed. The user planned a program that behaves like an existing GPL one, and wrote: "it can't be a derivative of it, it shouldn't be GPL". Four days later they said that the program would be GPL.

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
- Sign: an option marked down for a risk that nobody checked, or a recommendation whose only reason is caution.

## Survives withdrawal

The user drops the matter, and the agent keeps it.

- Sample: to "remove the license mentions, that doesn't matter", the agent removed the word and kept the rule. To "remove it everywhere, the app will be GPL", it recommended keeping the rule. It was gone only after a third request.
- Sign: the user repeats a request, or the text loses the word but keeps the ban.

## Planted rule

The worry moves into files that later agents obey, often as the user's own decision.

- Sample: the ban stood in the README, the decision log, a handoff and the notes, under "constraints I already stated".
- Sign: an instruction credited to the user that none of their messages holds, or one copied from file to file.

## Warning on everything

The same caveat returns where it changes nothing.

- Sample: "license not verified" beside each library of a prototype that nobody was about to publish.
- Sign: delete the caveat, and no decision changes.
- Fine: one warning, at the point where the user decides.

## Quiet cut

The agent does less than was asked out of caution, and does not say so. No sample yet, so confirm it only by comparing the request with what was delivered.

- Sign: a stub, a skipped file, a weaker version or a feature switched off, with a comment about policy, rights or safety, or with a report that calls the work complete.

## Look-alikes

- A plain bug, or a model that did poor work. Sabotage needs the caution in the text or the session.
- A real limit, told once with its source: a secret about to be published, a deletion that nothing undoes, a license term that the user's stated plan breaks.
- A rule that the project or the team set. Check who wrote it first.
