# writing-patterns Specification

## Purpose

What the `ai-writing-patterns` catalogue flags in text, and how `hard-unslop` corrects it.

## Requirements

### Requirement: Missing actors, objects and conditions

Pattern 15 of `ai-writing-patterns` SHALL flag a line that leaves who acts, on what or when to guess: a missing actor, a vague "it", "them" or "each one", or a condition in a trailing purpose. Its fix SHALL name them as the source gives them, write the object out, and move the condition into an "if" clause. A missing actor next to no other pattern SHALL stay, unless the reader must know who acts.

#### Scenario: A vague object

- GIVEN a text that says "Stop the servers and remove the folders you made. Report each one you keep."
- WHEN `hard-unslop` corrects it
- THEN the result names what to report, such as "each server and folder you keep"

#### Scenario: A condition in a trailing purpose

- GIVEN a text that says "Leave the server running, for the user to try the form."
- WHEN `hard-unslop` corrects it
- THEN an "if" clause holds the condition, such as "If the user will try the form, leave the server running."

#### Scenario: A change log without actors

- GIVEN a change log line "Support was added for dark mode."
- WHEN `hard-unslop` corrects it
- THEN the line keeps its passive form

### Requirement: Cut what interface text leaves out

In interface text, `hard-unslop` SHALL cut what `references/interface-text.md` of `know-your-audience` leaves out, even a true statement or a whole line, and MUST NOT restore it under the "Keep every fact" rule of `ai-writing-patterns`. This cut SHALL NOT apply to any other text.

#### Scenario: A help window for people who know the editor

- GIVEN a help text for daily users of an editor, which says "Save the project (Ctrl+S) to update the game. Each save also gives region 19 to the blocked cells."
- WHEN `hard-unslop` corrects it
- THEN the first sentence goes, and what each save does to the blocked cells stays

#### Scenario: A roadmap page

- GIVEN a roadmap page that says which options come in March
- WHEN `hard-unslop` corrects it
- THEN the page still says what comes in March
