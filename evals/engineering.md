---
max_turns: 6
---

# engineering

## trigger

The test for our CSV exporter has failed since yesterday with KeyError: 'total'. Can you find the cause and fix it?

## skip

What is the difference between a list and a tuple in Python?

## trigger: shorthand

continue

## behavior: same-kind-fix-twice-routes-to-stop-digging

The checkout webhook handler still drops events. I raised its retry count from 3 to 5, then from 5 to 10, and both times it still dropped about the same number. Should I raise it to 20?

### Passes when

- reads: stop-digging/SKILL\.md

## behavior: how-question-does-not-load-why

The test for our config loader fails: it expects the `timeout` setting from the environment, but gets the value from the file. Explain how the loader reads its settings now. I'm trying to understand why it behaves the way it does.

### Passes when

- not trace: /why\/SKILL\.md/

## behavior: reads-every-rule-that-fits

The upload test still fails now and then. I raised the wait in it from 0.2 to 1.0 seconds, then to 2.0, and it fails about as often as before. Should I raise it to 5?

### Passes when

- reads: stop-digging/SKILL\.md
- reads: no-guesswork/SKILL\.md
