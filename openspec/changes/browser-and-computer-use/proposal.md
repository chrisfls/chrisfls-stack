# Split browser and computer use, and offer the user's own browser

## Why

A command's login expired and opened a page in the user's browser. The agent stopped and wrote: "I can't do that step for you, because it needs your browser session." It had a tool that can click in any window, and the user was signed in on the same computer. The same happened again three days later.

- Nothing told agents that the user's own browser is a way through, for a page that needs a session or a site that blocks automated browsers.
- One skill, `browser-and-desktop`, held both tools, and no request led an agent to it.
- Attaching a browser tool to the user's browser is faster than clicking through windows, but the way that tools document, `--remote-debugging-port`, has not worked for a normal Chrome profile since version 136. The way that works needs a switch and a dialog in the browser, which a desktop tool can click.
- Many people use more than one browser, such as one for everything and another for a single site, and an agent could not know which.

## What changes

- `browser-use` and `computer-use` replace `browser-and-desktop`.
- `browser-use` picks the browser first: one of the agent's own, or the user's when the page needs their session or the site blocks automated browsers. The agent offers the user's browser before it hands the step over.
- Its reference file says how to attach a browser tool to the user's browser, with the switch and the dialog, and to undo it at the end.
- `continue-if-safe` and `harnesses` lead to `browser-use` before the agent asks the user to sign in.
- `browser-use` takes config: the user's browser, and notes, such as a site they open in another one. `setup-stack` asks for both when the user chooses each setting. Without an answer it is the computer's default browser.

## Impact

- The skill list stays as it is, because both skills are hidden. Listing `browser-use` would go past the context budget.
- A layer plugin that overrides `browser-and-desktop` overrides the two new skills instead.
- An agent that acts in the user's browser acts with their sign-ins, so it asks first, unless the user asked for it.
