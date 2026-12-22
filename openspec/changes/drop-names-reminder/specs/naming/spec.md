## REMOVED Requirements

### Requirement: A reminder after writing a design

**Reason**: A hook is only for a large saving in context, and this one saves none. The `naming-things` skill already tells the agent to list its provisional names.

**Migration**: None. The rule in `naming-things` stays.

### Requirement: One reminder across layer plugins

**Reason**: It says how layer plugins share the reminder, which is gone.

**Migration**: Run `scripts/install-adapter.sh` in each layer plugin, which removes its copy of the hook.
