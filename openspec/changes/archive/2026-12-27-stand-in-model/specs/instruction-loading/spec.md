## REMOVED Requirements

### Requirement: Canary check for maintainers

**Reason**: `scripts/harness-test.sh` checks the same in each harness, with a stand-in for the model, without a prompt sent by hand. The capability `harness-tests` has the requirement.
**Migration**: Run `scripts/harness-test.sh` after a change to an adapter, a manifest, a hook, the session context or the loading of `AGENTS.md`.
