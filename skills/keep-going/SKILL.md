---
name: keep-going
description: Use when the user turns the Keep going hook on or off, or asks whether it is on.
disable-model-invocation: true
---

# Keep going

Keep going is a hook that runs when a turn ends. When the agent left a step waiting for the user that it could take itself, the hook sends it back once, to sort the step by `chrisfls-stack:continue-if-safe`. It starts off, and spends no tokens while it is off.

Run `<this skill's folder>/../../scripts/keep-going.sh <command>`:

- `on` or `off`, as the user says. `on low` only when they ask for the lower effort.
- With neither word, `status`, then the opposite of what it prints.
- `status` alone, when the user only asks whether it is on.

The choice holds in every harness on this machine, from the next turn that ends and in later conversations. Tell the user what the last command printed, and how to undo it. Change it only when the user asks.
