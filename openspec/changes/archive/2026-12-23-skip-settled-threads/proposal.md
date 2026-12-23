## Why

`dispatch-prompt` found several threads that could match a ticket and asked which one to use. The user answered that they were settled and asked for a new thread. It asked again before it started one, because nothing told it what a settled thread is. It had also searched before it noticed that the request held no prompt to send.

Issue: https://github.com/chrisfls/chrisfls-stack/issues/115

## What changes

- `dispatch-prompt` leaves settled threads out of the matches, unless the user names one.
- When the user asks for a new thread, or turns the matches down, such as by saying they are settled, it starts one at once and does not ask again. The two places that said how to start a thread are now one step.
- When the request holds no prompt, it asks for one before it searches.
- The T3 Code file of `harnesses` says what a settled thread is, and which tools show it, because `t3_thread_search` returns settled threads without marking them.

## Impact

- `skills/dispatch-prompt/SKILL.md`, which gets shorter, `skills/harnesses/references/t3-code.md` and the `dispatch` spec.
- T3 Code also settles a thread by itself, such as when its pull request closes or it goes quiet. A prompt for such a thread now starts a new one, unless the user names the settled thread.
- To undo it, revert the merge.
