---
name: stop-digging
description: Use when a problem persists after two fixes or changes based on the same idea, such as the same kind of fix tried twice.
disable-model-invocation: true
metadata:
  owner: engineering
  index: engineering
  index-trigger: when the same kind of fix failed twice
---

# Stop digging

Two attempts share an idea when they assume the same cause or the same fix, even if their code differs.

1. Make no further change based on the idea.
2. Write the idea in one sentence: "<cause> makes <symptom>".
3. Name a check whose result differs when the idea is false, and run it.
4. If the check refutes the idea, revert every attempt based on it, and look for another cause with [[skill:no-guesswork]].
5. If the check confirms it, make one more attempt, shaped by what the check showed.
6. Stop and report the idea, each attempt, the check and its result, and ask how to go on, when:
   - that attempt failed too;
   - you have no other cause to test;
   - the next attempt can't be reverted, or takes more than about ten minutes.
     - A full CI run.
