---
name: no-guesswork
description: Use when a test fails, a bug is reported, or code behaves unexpectedly.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  index: engineering
  index-trigger: when a test fails or code misbehaves
---

# No guesswork

Find the cause by observing the system, not by patching on a hunch. A plausible first idea anchors everything read after it.

- Reproduce the failure before changing code.
  - A reproduction counts only when it shows the same signal as the reports, such as the same error or packet sequence, not only the same symptom.
- A fix counts only when that reproduction passes afterwards.
- Read the actual state before theorizing about the code.
  - Add logging or a breakpoint when the state is not visible.
  - Inspect large state through targeted fields, matches, or chunks. Filter and cap data at the source with explicit line, byte, item, or match limits. Avoid dumping recursive trees, full diagnostics, or whole files. Formatting or paging output alone does not limit its size.
- If it once worked, bisect the difference instead of reasoning about it.
  - `git bisect`, or halving the input, the configuration or the change.
- Keep two or more candidate causes, likeliest first, and run the check that tells them apart.
  - A stale build, the wrong file or the environment comes before a race or a compiler bug.
  - Prefer a fact that only one cause explains. A slow p99 fits most causes and rules out none.
  - Compare with a control, such as the same requests with the new flag off, and keep only the facts that differ from it.
- Change one thing at a time, and state the result you expect before you run it.
- Fix the first place the system went wrong, not where the symptom showed. A guard is a fix only when the state it handles is legitimate.
- Once you know the cause, search for the same fault elsewhere, and report what you find.
- Fix those places only when the request covers them, as [[skill:no-gold-plating]] says.
- Rerun an intermittent failure until a pass means something.
  - A bug that fails one run in five needs about 14 clean runs to rule out.
- When a test looks wrong, say so and stop, instead of changing it to pass.
