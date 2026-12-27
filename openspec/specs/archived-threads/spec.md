# archived-threads Specification

## Purpose

How a user reviews, protects and deletes the threads they archived, in every harness that can archive a thread and delete it for good.

## Requirements

### Requirement: One script for every app

`scripts/archived-threads <app>` SHALL give the same commands for each app it covers, and each file of `skills/harnesses/references/` SHALL name its `<app>` or say that the harness has none. The script SHALL stop when an app's storage lacks a table or column it reads.

#### Scenario: An app without an archive

- GIVEN an app that cannot archive a thread
- WHEN the script lists its archived threads
- THEN it says that the app has no archive, and names `--all`

### Requirement: Audit threads that are not archived

For an app whose class allows it, `--all` SHALL make `list`, `star` and `delete` cover every thread, archived or not, with its age since the last use. A thread in use SHALL be listed with that reason and never deleted. The automatic rule SHALL NOT cover a thread that is not archived.

#### Scenario: Nothing is archived

- GIVEN an app with `--all` and no archived thread
- WHEN the user asks which old threads they could delete
- THEN the agent offers the list with `--all`, and says that the user never archived those threads

### Requirement: Review archived threads

`list` SHALL show each archived thread with its ID, title, creation date, archive date, age, measured size and star, sorted and filtered by age or size. It SHALL say what the size holds and that it is not exact disk space, and SHALL say so when the app gives no size or no archive date.

#### Scenario: Find the largest old threads

- GIVEN archived threads of several ages and sizes
- WHEN the script lists them with `--sort size --older-than 30`
- THEN it shows only those archived at least 30 days ago, the largest first

### Requirement: Show the review as a page

`list --html <file>` SHALL write the listed threads as one page that needs no other file, with a treemap, whose areas are sizes and whose colors are ages, and a table. The page SHALL add up the threads picked in it, SHALL NOT let a protected thread be picked, and SHALL only copy a request for the chat, never delete or star by itself.

#### Scenario: Pick threads on the page

- GIVEN the user picked threads on the page and pasted the request it copied
- WHEN the agent reads the request to delete them
- THEN it runs the preview, and asks the user to confirm before it deletes

### Requirement: Protected threads are never deleted

The script SHALL keep out of every deletion a thread that is starred, pinned, or still running where the app says so, and one that would take such a thread with it. It SHALL stop when it cannot read the stars.

#### Scenario: A starred thread matches a deletion

- GIVEN a starred thread that matches the filters or the automatic rule
- WHEN a deletion runs
- THEN the thread stays, and the output says that it is starred

### Requirement: Confirm a preview before deleting

The script SHALL delete threads by hand only with the code of a preview of those same threads, and the skill SHALL have the agent give that code only after the user confirms the preview.

#### Scenario: The threads changed after the preview

- GIVEN a preview and its code
- WHEN one of its threads is starred before the code is used
- THEN nothing is deleted, and the script asks for a new preview

### Requirement: Automatic deletion is opt-in

Automatic deletion SHALL be off for each app until the user confirms a rule by age, size or both, with a preview of what it matches. The script SHALL NOT schedule itself. It SHALL print the command to schedule, which works without the user's shell settings and after an update moves the script.

#### Scenario: No rule was confirmed

- GIVEN no saved rule for the app
- WHEN `auto run` runs
- THEN it deletes nothing
