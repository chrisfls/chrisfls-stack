<!-- covers: vendor/sources.tsv scripts/vendor-fetch.sh skills/how/LICENSE skills/teach/LICENSE skills/restate/LICENSE skills/catch-me-up/LICENSE skills/shift-left/LICENSE skills/unslop/LICENSE skills/why/LICENSE skills/benchmarking/LICENSE skills/blast-radius/LICENSE skills/best-of/LICENSE skills/testing/LICENSE -->
# Credits

These skills come from [pstack](https://github.com/cursor/plugins/tree/main/pstack), which is MIT licensed. Each keeps a copy of pstack's license in its `LICENSE` file.

| Skill | pstack skill | How |
| --- | --- | --- |
| `unslop` | `unslop` | copied unchanged |
| `why` | `why` | copied unchanged |
| `how` | `how` | adapted: shorter description and steps, and its subagent call goes through the `harnesses` skill |
| `teach` | `teach` | adapted: shorter description and steps, other skills named as `[[skill:<name>]]`, and its diagram rules moved to a reference file |
| `restate` | `in-your-own-words` | rewritten |
| `benchmarking` | `benchmark-checklist` | rewritten |
| `blast-radius` | `blast-radius` | rewritten |
| `best-of` | `arena` | rewritten: a number of agents and rounds the user sets, a combination that must beat the strongest single result, a question only for a choice the criteria leave open, one set of checks for every result, and no fixed models or judge from another vendor |
| `catch-me-up` | `ketchup` | rewritten |
| `shift-left` | `correct` | adapted: renamed, with its advice split into references by destination |
| `testing` | `principle-test-behavior-not-implementation` | rewritten |

`vendor/sources.tsv` lists the files copied from pstack, each at a pinned commit of [cursor/plugins](https://github.com/cursor/plugins): the two skills copied unchanged, and the license of each skill above. `scripts/vendor-fetch.sh` copies them again.
