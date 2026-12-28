---
name: measure-twice
description: Use when designing something to build, or when proposing, comparing or writing up a design.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  index: engineering
  index-trigger: when designing something
---

# Measure twice

Check a design against what already exists and against the user's own words before you show it. Skip this for a small change that follows a pattern the project already has.

## What already exists

- Before you choose an approach, search for products, tools and libraries that already do the job, on the web and in the project. Search for the whole job first, not only for the parts you would build it from.
- Read the documentation or source of the best ones, not only their search results.
- Offer adopting or extending the best one as an approach. Recommend building only what they lack.
- Say what you searched for, and what each one you looked at does and lacks. When you cannot search the web, say so, and mark what you name from memory as not checked.

## The user's own words

- Reread the request at its source: each message, and each comment or document it links to. Never work from a summary of it.
- List every requirement, small ones too, in the user's own words. Beside each, say whether the design meets it, and what proves that: tried, and where, or only read.
  - A trial somewhere the user does not work, such as on another system, proves nothing about where they do.
- When the design breaks a requirement, look for one that does not, even if the user's notes or an earlier session settled on it.
- Open with the requirements that are not met or not proven, before the design. Show the rest of the list after it.

## Who checks

- For an important design, such as one that is costly to build or hard to undo, start two reviewers that see neither your check nor each other's: one checks the design against the requirements at their source, and one tries to disprove its facts. Start them as [[skill:orchestrate]] says, and fix what they find before you show the design.
- When other agents design for you, put both checks in each one's brief, and run them again on the design you make from theirs.
