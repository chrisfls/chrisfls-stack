# Tasks

The test of this change: `evals/create-layer-plugin/20261220T0311Z.md`, which checks that the command runs the script with the default base.

## 1. The script

- [x] 1.1 Write `scripts/create-layer-plugin.sh`
- [x] 1.2 Let `scripts/skill-index.sh` leave a new, empty index unwritten
- [x] 1.3 In a sandbox, create a layer plugin on chrisfls-stack, and a second one on the first, with local bare repositories as remotes
- [x] 1.4 Check both with `claude plugin validate .` and `check-sync.sh`
- [x] 1.5 Create a layer plugin on two bases that pin chrisfls-stack behind its default branch, and let `check-sync.sh` pass a submodule detached on a commit that origin holds

## 2. Harnesses

- [x] 2.1 Claude Code: install the second layer plugin in a temporary configuration, and check which plugins it brings and which skills load
- [x] 2.2 Amp: load the three layers from a temporary configuration folder
- [x] 2.3 Codex: install the three layers in a temporary `CODEX_HOME`, and read the model's skill list
- [x] 2.4 Antigravity: validate and install each layer in a temporary `HOME`

## 3. Skill and docs

- [x] 3.1 Write the `create-layer-plugin` command skill, and its row in the README catalog
- [x] 3.2 A change test for it. A command that only the user can invoke, and that no index lists, needs no persistent trigger or skip case
- [x] 3.3 Add the layers section to `docs/Building-on-it.md`

## 4. After merge

- [ ] 4.1 Archive this change on `master`, and publish the wiki
