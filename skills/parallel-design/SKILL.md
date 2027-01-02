---
name: parallel-design
description: Use when the user wants several agents to design or redesign something visual, such as a screen, a page or an icon.
disable-model-invocation: true
---

# Parallel design

Several agents design something visual, and you choose from the request who sees the current design, what to combine and when to run another round. Follow [[skill:best-of]] and its `references/rounds.md`, except:

## Who sees the reference

A reference is a text, an image or an implementation that a design can start from. A based agent gets it. A free agent does not, and is never told that one exists.

- **Refine**, such as "improve this screen", a design given to start from, or an unclear request when one exists: two based agents and one free.
- **New**, such as "a new design", or nothing to start from: three free agents.

The user's words win, such as "all from this one" in every round, or "all from scratch" in the first. `4x2` is four agents in each of two rounds, and `4` sets only the agents. Of three or more that refine, one is free. Of two, none.

Before the start, say in one line how you read the request, who starts from what, and the most agents and rounds, by default nine in three. Then start without waiting.

## Free agents

- In place of the user's words, the brief says what the design must do for its users, worked out from the request and the reference, with nothing on the reference's looks or layout. Add each wish the user stated, and what they said to keep. For the look of another screen, give its colors and type, never its layout.
- Give each one a direction of its own: a sentence on what the design is organized by, such as "one decision at a time" or "a map of the projects", never on its looks. No two may lead to the same layout.
- Start each in an empty folder, never in a worktree, which holds the current design.

## Combining

- Combine only based results. Take a part of a free one only when the user names it or left the choice to you.
- When structures differ, pick one as the base, and take from the others only what fits it.
- After a round of only free agents, show the designs side by side, with your pick, and ask which to follow and what the user likes in the others. Go on with your pick when [[skill:autonomous-mode]] is on or the request leaves the choice to you, such as "you decide".
- After any other round, ask nothing. When a free design beats the combined one as a whole by the criteria, it becomes the result, and you say so. Never replace a design that the user chose, or its improved version: show the better free one beside it.

## Rounds

- Run another round while you can name a concrete weak point for it to fix. Stop also when a round improved nothing, or after the third or the last that the user set.
- Each round after the first is a refine round: its based agents start from the last result, its free agent gets a new direction, and every brief asks for what the weak point lacks.
- End with the finished design, tried as its user would, and beside it the designs that did not win, such as an improved version of today's. Say what came from where, and that the user can name parts to add.
