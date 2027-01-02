# Developing chrisfls-stack

This repository is a plugin that installs a set of skills, and the few pieces that deliver them, into Claude Code, Amp, Codex, Antigravity and OpenCode. These guidelines are for agents that work on the repository. They are not part of what the plugin installs.

## Philosophy

Treat the agent as a genius with ADHD: it already knows how to do most work, and it loses its way when too much competes for its attention. The stack helps it find the right knowledge at the right moment, and keeps everything else out of its sight.

- Hide each thing until the moment an agent needs it. This is a design goal, and every change is held to it, as `stack-principles` says.
- Follow Pareto: keep the 20% that gives 80% of the results. Look for something to cut or sharpen before you add anything.
- Teach concepts in skills. Leave how to use them, and in what order, to the agent, except in the few skills that are procedures.
- Prefer a skill to a script, and either one to a hook.
- Fix what an agent did wrong on both sides: in the plugin's `skills/`, even if you have seen the mistake only in work on this repository, and in the repository skill that covers the same step, if there is one. A fix only in `.agents/skills/` or this file never reaches users' projects, where agents do the same. `stack-principles` says more.

## Public content

This repository is meant to be public.

- Never add names, URLs, repositories, people, processes or data that belong to an employer, client or product. Write skills in general terms, such as "the team's issue tracker".
- Never reveal a specific plugin that builds on this one: not its name, what it holds, or that it exists. Saying who maintains this repository is fine.
- In commit messages and files here, call the person who asked for or decided something "the maintainer", never by name, and leave out their personal settings and preferences.
- Before each commit here, read the staged diff, `git diff --cached`, and the commit message for anything these rules forbid.

## Committing

- Land each change through a pull request, also one that the maintainer asked for, as `propose-changes` says. Never commit it on `master`.
- Never name a conflict on the context count of `README.md` in a reply or a pull request body, neither as a risk nor as a step after merging. A script sets the count: once two branches conflict on it, merge, run `scripts/check-context-cost.sh --approve` with the README's token figure, and push.
- Never commit secrets. Skills and scripts read settings from environment variables with fixed names, and document each name they read.
- Run `claude plugin validate .` from the root of the repository you commit in, before each commit.
- Write each commit subject and pull request title as a plain sentence, such as "Add a budget for the idle context", never with a Conventional Commits type, such as "feat(budget): add a budget".

## Repository skills

The rules for developing this repository live in repository skills, in `.agents/skills/`, where Amp reads them. Claude Code reads them through the links in `.claude/skills/`. The plugin loads only the skills in `skills/`, so its users never get these. Load the one for a change before making it:

- `stack-principles`: deciding what to add, change or remove, and where it belongs.
- `writing-skills`: a skill, a template or an index skill.
- `writing-scripts`: a script, a command-line tool or plugin code.
- `override-skills`: a skill that changes a skill of another plugin, or a split that lets one do so.
- `harness-parity`: anything that differs between harnesses, an adapter, a hook, or vendoring this repository.
- `audit-skill-size-exceptions`: a skill past the size limit, or a split skill whose every use reads the same reference file.
- `update-model-picks`: a new version of a model family that `right-size-agents` names, or which model does a kind of job.
- `update-writing-patterns`: a pattern of `skills/ai-writing-patterns`, or a check of its sources for new ones.
- `skill-tests`: testing a skill after an agent made a mistake that it should have prevented.
- `cache-docs`: caching or refreshing an outside document that a skill needs, or removing links from skills.
- `propose-changes`: landing a change, a page of the wiki, or a pull request, whose body follows `.github/pull_request_template.md`.
