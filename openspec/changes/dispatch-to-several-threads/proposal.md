## Why

The maintainer wanted "fix conflicts" sent to the threads of three pull requests, and had to run `dispatch-prompt` three times within a minute, once for each. The skill speaks of one target, one prompt and one thread throughout, so nothing says how to share out a request that names several. [Issue #149](https://github.com/chrisfls/chrisfls-stack/issues/149) asks for dispatching to multiple threads.

## What changes

- A request to `dispatch-prompt` may name several targets. Each goes to the thread that works on it, or to a new thread of its own.
- Targets that one thread already works on go to it in one message.
- An unclear target holds up only itself: the agent sends the others, then asks about all the unclear ones at once.
- The dispatching thread is archived only once every prompt has reached a thread.

## Impact

- The links of two issues that no thread works on now start two threads, where the skill used to allow one for both.
- Some lines of the skill are shorter, with the same meaning, to keep it under the size limit.
