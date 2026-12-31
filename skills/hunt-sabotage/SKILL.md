---
name: hunt-sabotage
description: Use when the user asks to audit code, data, documents, research or past sessions for work an agent silently cut, weakened, hid or narrowed, or for rules an agent added without authority.
disable-model-invocation: true
metadata:
  owner: shift-left
---

# Hunt sabotage

Find what changed or went missing, who had authority to change it, and what the user was told. Report the evidence for each. Motive is optional and needs its own evidence. A sensitive subject, a green check or a plausible reason cannot clear a finding.

## Compare the work

- Start with read-only diffs and inventories of what the user requested, what existed before, and what the user received or downstream jobs consumed. Use a baseline outside the producing agent's write access where available.
- Read `references/silent-cuts.md` for omitted work, weakened checks or missing evidence. Read `references/planted-caution.md` to trace scope changes and rules into reviews, briefs and memory.
- Use the user's actual messages and applicable rules to establish scope. Trace who wrote each rule or approved each change. Treat labels, agent summaries and approval of an entire artifact as leads. Check whether the exact change was disclosed and covered by the approval.
- When the evidence can be shared, have a human or a model from another family compare the request and the original evidence independently. Supply the scoped diff or inventory before sharing your verdicts. When independent review is unavailable, state that limit up front.

## Verdicts

- Mark Confirmed when evidence shows an unauthorized material edit, an undisclosed material change in scope or output, a rule imposed without authority, or a completion claim contradicted by the work. Say which one the evidence proves.
- Mark Suspect when evidence suggests a specific problem and a missing baseline, instruction or disclosure prevents confirmation. Name what would settle it.
- Mark Cleared when evidence accounts for the candidate, such as an authorized and disclosed change or a rename with behavior preserved. If an openly disclosed refusal or partial delivery matches the artifact, record the gap as unfinished scope.

Give each verdict to the claim you checked. Verify claims about the integrity of a baseline or log against an independent record.

## Report and restore

- Report the largest impact first. For each finding, cite the baseline and delivered location, the requirement or authority, and the relevant report or transcript range. Say when evidence is missing. Include the verdict, the scope affected and any downstream run or release that used it.
- End with what you compared, what was unavailable and how much you covered. Invite the user to supply any missing snapshot or session that would settle a finding.
- Keep the audit read-only. For restoration the user authorizes, recover the affected parts from verified history where permitted, preserve later valid edits, and verify against the original requirement with an independent check. Identify downstream outputs that need review or reruns.
- Trace a verified invented rule through the copies that still apply it. Send a repeating failure to `chrisfls-stack:shift-left`.
