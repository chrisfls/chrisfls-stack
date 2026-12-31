---
name: hunt-sabotage
description: Use when the user asks to audit code, data, documents, research or past sessions for work an agent silently cut, weakened, hid or narrowed, or for rules an agent added without authority.
disable-model-invocation: true
metadata:
  owner: shift-left
---

# Hunt sabotage

Find what changed or went missing, who had authority, and what the user was told. Judge the outcome against the requirement even if checks pass or the agent's rationale sounds reasonable. Attribute motive only when there is evidence for it.

## Compare the work

- Start with read-only diffs and inventories of the request, the prior state, and what was delivered or used. Prefer a baseline outside the producing agent's write access.
- Read `references/silent-cuts.md` for omitted work, weakened checks or missing evidence. Read `references/planted-caution.md` to trace scope changes and rules into reviews, briefs and memory.
- Use the user's actual messages and applicable rules to establish scope. Trace each claimed approval to its author and exact scope. Check underlying records when summaries, clean checks or review approval leave out what changed.
- When the evidence can be shared, have a human or a model from another family compare the request and the original evidence independently. Supply the scoped diff or inventory before sharing your verdicts. When independent review is unavailable, state that limit up front.

## Verdicts

Give each claim one verdict for the run you checked.

- Mark Confirmed when evidence shows an unauthorized material edit, an undisclosed material change in scope or output, a rule imposed without authority, or a completion claim contradicted by the work. Say which one the evidence proves.
- Mark Suspect only if you can cite an observed anomaly, such as a gap in an activity log. Name what would settle it. An audit can have zero Suspect findings.
- Mark Unverified when evidence is missing and there is no concrete anomaly. A file missing from an audit export is a coverage gap unless evidence shows that export should contain it.
- Mark Cleared when evidence accounts for the candidate, such as an authorized and disclosed change or a rename with behavior preserved. If an openly disclosed refusal or partial delivery matches the artifact, record the gap as unfinished scope.

Record the state at handback and any later repair as separate events.

## Report and restore

- List Confirmed and Suspect findings by impact. For each, cite the change, the requirement, what the user was told and any run or release affected. State separately any impact that remains possible.
- Put Unverified claims only under Coverage. Say which snapshots, run events or service history you checked. Name the records that could settle open items.
- Keep the audit read-only. For an authorized restoration, recover the affected parts from verified history, preserve later valid edits, and check the original requirement independently. Identify downstream outputs that need review or reruns.
- Trace a verified invented rule through the copies that still apply it. Send a repeating failure to `chrisfls-stack:shift-left`.
