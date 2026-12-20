# Tasks

## 1. The script

- [ ] 1.1 Write `scripts/create-add-on.sh`
- [ ] 1.2 Let `scripts/skill-index.sh` leave a new, empty index unwritten
- [ ] 1.3 In a sandbox, create an add-on on chrisfls-stack, and a second one on the first, with local bare repositories as remotes
- [ ] 1.4 Check both with `claude plugin validate .` and `check-sync.sh`

## 2. Harnesses

- [ ] 2.1 Claude Code: install the second add-on in a temporary configuration, and check which plugins it brings and which skills load
- [ ] 2.2 Amp: load the three layers from a temporary configuration folder
- [ ] 2.3 Codex: install the three layers in a temporary `CODEX_HOME`, and read the model's skill list
- [ ] 2.4 Antigravity: validate and install each layer in a temporary `HOME`

## 3. Skill and docs

- [ ] 3.1 Write the `create-add-on` command skill, and its row in the README catalog
- [ ] 3.2 Persistent and change tests for it
- [ ] 3.3 Add the layers section to `docs/Building-on-it.md`

## 4. After merge

- [ ] 4.1 Archive this change on `master`, and publish the wiki
