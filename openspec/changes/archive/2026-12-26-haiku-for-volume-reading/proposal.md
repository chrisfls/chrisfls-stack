# Give analysis in volume back to Haiku

## Why

The change `picks-for-sonnet-and-opus-5-6` took every job from Haiku at extra high thinking, because Sonnet at low scores higher on the AA Index. That index does not measure reading many small items. In our own trial of that kind of work, Haiku at extra high missed nothing, at a quarter of the cost of Sonnet at low. The maintainer asked whether Haiku was not the better pick for volume, and it is, as long as nothing gets changed.

That change also left one job on Haiku at high: researching a job to rate it. Sonnet at low is far better there, and it is one short read, so its cost matters little.

## What changes

- Analysis in volume that only reads, such as the cause of each of 3,000 tickets, goes to Haiku at extra high instead of Sonnet at low. Each agent gets at most 100,000 tokens to read, because Haiku's price jumps there.
- Edits in volume go to Sonnet at low, simple ones too. Agents took one off for rote work and one more for volume, and so gave simple edits in volume to Haiku at medium. The volume axis now says that rote work stays at -1.
- Researching a job to rate it goes to Sonnet at low instead of Haiku at high. On Google's models it stays on Hydrogen at high, because both places are Hydrogen there and the job would only think less.

Finding, collecting and checking in volume do not change: they stay on Haiku at low or medium.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- OpenAI's models follow by position: analysis in volume goes back to Luna at extra high, and rating a job goes to Terra at low.
