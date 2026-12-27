---
name: writing-scripts
description: Use when writing or changing a script, command-line tool or plugin code in this repository, or when choosing a language for one.
---

# Writing scripts

## Languages

- Write scripts and command-line tools in Bash.
- Use Python only when a Bash version would be impossible to maintain or too slow. Say why in the commit message.
- Use TypeScript only for harness plugin code whose API requires it, such as the Amp adapter in `index.ts` and `amp/`. Keep that code to calls into `scripts/`. Never write a script or command-line tool in TypeScript or JavaScript.
- `package.json` and `tsconfig.json` exist only to type-check the plugin code. Run `npm install` once, then `npm run typecheck` after changing a `.ts` file. Never add runtime dependencies to `package.json`.
- `package.json` keeps only the `typecheck` script, because scripts must run without `npm install`. Wire a lint or check, even one the user asks to run with npm, as a script in `scripts/` that `scripts/check-sync.sh` calls, and tell the user that `package.json` takes only `typecheck`.
- Open each script with a comment that says what it does, how to run it, and each environment variable it reads, or "Reads no environment variables."

## Tests

- Do not write unit tests for scripts. Test a script by running it for real in a sandbox: a temporary `HOME`, temporary folders, and local bare Git repositories in place of remote ones, so that nothing outside the sandbox changes.
- Never write tests that run a language model. A test, and any script it runs, must not start `claude`, `amp` or any other agent, or call a model API. A test of what a harness does may start it with `scripts/stand-in-model.py` in place of the model, as `scripts/harness-test.sh` does. Run checks that need a real model as `harness-parity` says. Only `scripts/skill-test.sh`, as `skill-tests` says, and the Stop hook `scripts/keep-going.sh`, when the user turns it on, start an agent.
- For how to write a test, load [[skill:testing]].
