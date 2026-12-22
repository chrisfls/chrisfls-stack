# Keep a pull request's title and body true after each push

## Why

Three pull requests kept text that a later push had made untrue:

- [#63](https://github.com/chrisfls/chrisfls-stack/pull/63) merged with a body that still said a reviewer's tool is used only when a rule allows it. A push 13 minutes after the last body edit had let the agent ask the user first.
- [#71](https://github.com/chrisfls/chrisfls-stack/pull/71) merged with a body that still said the agent asks whether to start a stopped app again. Later pushes had let the agent judge that from context.
- [#92](https://github.com/chrisfls/chrisfls-stack/pull/92) kept "three or more approaches" in its title for almost five hours after a push had made two the minimum.

`propose-changes` loaded only to open a pull request, and never said to look at the title and body again after a push. Agents often did it anyway, but nothing made them.

## What changes

- `propose-changes` also loads for pushing to a pull request.
- After a push to an open pull request, the agent rereads its title and body, and corrects in the same turn what the push made untrue.

## Impact

- `.agents/skills/propose-changes/SKILL.md`: its description and its last line. Text that repeats other text, or that no agent needs, is cut, which brings the body under the limit of 3,000 characters.
- `.agents/skills/propose-changes/references/pull-requests.md`: one line more.
- The rule holds for this repository and for each layer plugin that vendors it, not for other projects.
