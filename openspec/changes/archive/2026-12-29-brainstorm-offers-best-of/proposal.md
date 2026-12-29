## Why

A new design is often better when several agents each make one, blind to each other, and the best parts are combined. The maintainer has asked for that by hand in several recent designs. In one of them, five agents started from a loose idea before the requirements were agreed. All five designed something narrower than the maintainer wanted, and the whole round had to run again.

`brainstorm` agrees on the requirements first, so it is the right place to offer `best-of`, but it never mentioned it. The maintainer asked for it to offer `best-of` with combining often, once the first requirements are known.

## What changes

- After its approaches, `brainstorm` offers `best-of 3 & combine` as another way to go on, and says that it costs the work of three agents.
- It leaves the offer out of a small change, or one with a single right answer, because `best-of` would do that work once anyway.
- When the user takes the offer, the agents get the agreed requirements, not the approaches. The combined design then goes through the same review in parts and the same approval as any other.

The offer comes in the message with the approaches, not in one of its own, so that it costs the user no extra turn.

## Temporary names

None.
