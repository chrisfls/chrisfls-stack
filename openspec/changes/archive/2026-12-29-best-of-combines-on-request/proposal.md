## Why

`best-of` always ended by combining the results. The maintainer also has several agents do one task to choose between whole results, such as five designs of one system, each with a demo to try. Parts of such results do not fit together, and the choice is the user's. The maintainer asked for combining to be optional, and gave the way to write it: `best-of 2 & combine <task>` or `best-of 2 & join <task>`, with three agents by default.

## What changes

- By default, the lead stops after the judging: it shows every result with its strong and weak parts, names the one it would take, and the user chooses.
- `& combine`, `& join` or the same request in plain words has the best parts combined, as before.
- The number may follow the name, as in `best-of 5 <task>`.
- To stay within the size limit, two lines that agents follow anyway are gone: what a second round could still find, and leaving out a failed agent.

## Temporary names

None.
