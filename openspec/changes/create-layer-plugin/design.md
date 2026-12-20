# Decisions

The checks ran on 2026-12-19 and 2026-12-20, with Claude Code 2.1.340, Amp 0.0.1797724867, Codex CLI 0.174.0 and Antigravity 1.5.31. They used two layer plugins that the script made in a sandbox: A on a copy of this plugin, and B on A, each pushed to a bare repository.

## How each harness loads three layers

| Harness | Dependencies | What the user installs | What was checked |
| --- | --- | --- | --- |
| Claude Code | Installs a dependency's own dependencies: installing B installed A and this plugin. | Adds the marketplace of every layer, then installs the top layer. | `claude plugin install` and `claude plugin details`, and a session that loaded the three folders with `--plugin-dir`. It listed each layer's index skill and ran each layer's SessionStart hook. |
| Amp | None. | Clones each layer into its own folder in Amp's plugins folder. | `amp plugins list` showed the three adapters active, and `amp skills list` listed the skills of every layer. |
| Codex | None: installing B left A and this plugin uninstalled. | Adds every marketplace and installs every layer. | `codex debug prompt-input` listed the index skills of the three layers and none of their hidden skills. ⚠️ The SessionStart hooks did not run, because Codex runs them only after the user trusts them. |
| Antigravity | None. | Installs every layer. | `agy plugin validate` passed with the same two warnings as this plugin, and `agy plugin install` installed the three layers, each with its hook. ⚠️ No session ran, so whether its agent sees the skills is not checked. |

## The marketplace allows every marketplace below

Claude Code reads `allowCrossMarketplaceDependenciesOn` only from the marketplace of the plugin being installed. When B's marketplace allowed only A's, installing B did not install this plugin, though A's marketplace allowed it. So the script writes the base's marketplace and every marketplace the base allows into the new layer plugin's list. `plugin.json` lists only the base, since Claude Code follows the chain from there.

Each marketplace still has to be added by the user. Claude Code refuses a dependency from a marketplace the user has not added.

## An index that waits for its first skill

A new layer plugin has an index template and no skill, so `skill-index.sh --check` failed on it, and with it `check-sync.sh`. Two ways out:

- Leave the template out until the first skill. The layer plugin would then not be ready for a script or skill that generates skills into it, which needs an index to join.
- Have `skill-index.sh` skip an index that no skill joins and that was never written. This is the one chosen. An index that was written and has lost its last skill still fails, because that is a mistake to catch.

The script does not run `skill-index.sh` itself. It would run the copy under the base, which may predate this change and fail on the empty index. With such a base, `check-sync.sh` reports the empty index until the first skill joins it or the base updates its chrisfls-stack.

## A base that pins its submodules behind their branch

A base often pins its chrisfls-stack submodule a few commits behind that repository's default branch, between its updates. The script was run on two such bases, one layer plugin deep and two layer plugins deep. The script leaves such a submodule on its detached commit, because switching it to the branch would change the base, which the layer plugin's author does not maintain. `check-sync.sh` then failed on the detached HEAD, and would until the base moved its pointer. Two ways out:

- Keep the report, and let the layer plugin fail `check-sync.sh` until every base below it moves its pointers to their branch tips.
- Have `check-sync.sh` pass a submodule whose detached commit origin holds. This is the one chosen. Nothing there can be lost, and a commit made on it is not held by origin, so it still fails, as a detached root does.

In a checkout where every layer is the user's own, a submodule left detached behind its branch no longer gets a report either. Its parent still reports any commit that it does not record.

## A commit skill per layer plugin

The script writes `.agents/skills/commit-<name>`, which names the layer plugin's own submodule path, branch and scripts. One shared repository skill in this plugin would be linked into every layer plugin, and would also load here, where no layer sits above. It would sit beside the base's own commit skill too, with the same job. A layer plugin made before this script keeps the commit skill its maintainers wrote.

## Names and dependencies

- The layer plugin's name is its folder's name, because Amp names a plugin after its folder.
- The index skill takes the layer plugin's name unless `--index` gives another.
- The base goes in `vendor/<the last part of its URL>`, as this plugin goes in `vendor/chrisfls-stack`.
- The script reads JSON with awk instead of jq, so that a user needs only Bash and Git to run it.
