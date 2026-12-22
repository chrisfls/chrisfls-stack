## ADDED Requirements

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
