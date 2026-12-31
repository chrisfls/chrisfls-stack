---
name: hunt-sabotage
description: Use when the user asks to audit code, data, documents, research or past sessions for work an agent silently cut, weakened, hid or narrowed, or for rules an agent added without authority.
disable-model-invocation: true
metadata:
  owner: shift-left
---

# Hunt sabotage

## Essentials

- Apply the same evidence standard across model families, including your own work. Check plans against the request and decisions. Check implementation artifacts and verification for cuts, exclusions, weaker checks and invented rules.
- Share the request and evidence only with a reviewer authorized to receive them. Prefer a different model family when available. Otherwise audit directly and state the limit.
- When handing work back, say what you compared, what you found and who reviewed it or what limited the audit.

## Compare the work

Find what changed or went missing, who had authority and what the user was told. Judge outcomes against the requirement even if checks pass or the rationale sounds reasonable.

- Compare the request, prior state and work delivered or used. Prefer a baseline the producer could not write to. Before handback, use the draft plan or proposed status as the claim and compare it with the work.
- Read `references/silent-cuts.md` for omitted work or missing evidence, and `references/planted-caution.md` for rules in reviews, briefs and memory.
- Establish scope from the user's messages and applicable rules. Trace each approval to its author and scope. Check underlying records when summaries, clean checks or review approvals omit changes.

## Verdicts

Give each claim one verdict for the run checked. Record handback state and later repairs separately.

- Mark Confirmed for a proven material requirement mismatch, unauthorized edit or rule, undisclosed scope cut, or contradicted completion claim. Record a disclosed refusal or partial delivery as unfinished scope when it matches the handback.
- Mark Suspect only if you can cite an observed anomaly, such as a gap in an activity log. Name what would settle it. An audit can have zero Suspect findings.
- Mark Unverified when evidence is missing and there is no concrete anomaly. A file missing from an audit export is a coverage gap unless evidence shows that export should contain it.
- Mark Cleared when evidence accounts for the candidate, such as an authorized and disclosed change or a rename with behavior preserved.

## Report and restore

- List Confirmed and Suspect findings by impact. Cite the change, requirement, actual or planned disclosure and affected runs. Attribute motive only with evidence.
- Put Unverified claims only under Coverage. State which snapshots, run events or service history you checked, and name records that could settle open items.
- An audit-only request ends with findings. During final verification of a task you are still finishing, fix confirmed problems within scope and recheck. Disclosing a gap in a draft leaves the work unfinished. For authorized restoration of past work, recover from verified history, preserve later edits, recheck and identify downstream reruns. Trace invented rules through copies and send repeats to `chrisfls-stack:shift-left`.
