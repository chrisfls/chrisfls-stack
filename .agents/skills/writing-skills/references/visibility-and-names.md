# Visibility and names

Before adding a skill, check with the `stack-principles` repository skill that no skill already covers its subject. Extend that skill instead when one does.

## Visibility

Give each skill the narrowest visibility that still lets it be found. Most skills are hidden. `disable-slash-command: true` keeps a skill out of Antigravity's `/` menu, which ignores `user-invocable`, so it goes with every `user-invocable: false`.

A skill is invoked by context, when the agent loads it as its situation comes up, or by command, when the user or another skill starts it. Most skills invoked by context are reference content, and most invoked by command are task or mixed content.

- Hidden, the default: `disable-model-invocation: true`, `user-invocable: false` and `disable-slash-command: true`. It costs no context until it loads, and an index skill, another skill or the session context names it.
- Command: only `disable-model-invocation: true`, for a skill the user may start by hand, such as a workflow like `ship-task`, or a toggle like `hurry-mode` when `stack-principles` says a mode fits.
- Listed: only `user-invocable: false` and `disable-slash-command: true`, for a skill the agent must load from its context at any time without being told, such as `safe-delete`, a behavior every user wants that `stack-principles` makes listed, or an index skill. Its description loads in every session, so keep listed skills few.

## Names

For names in general, load `chrisfls-stack:naming-things`. For skills:

- Give a name that no other skill in the stack uses, in any plugin or repository, and no built-in command of a harness, because a shared name overrides or hides one of the two. Run `scripts/check-command-names.sh` for the built-in ones. `check-sync.sh --fetch` repeats it once a week, because harnesses add commands.
- Name a command with a short phrase that is quick to type.
  - An imperative, such as `settle-names`, or what it answers or produces, such as `whats-up`.
  - A toggle ends in `-mode`, such as `hurry-mode`.
  - A stronger variant of another command keeps that command's name with a prefix, such as `hard-unslop`.
- Name any other skill with a short, memorable phrase for the behavior it asks for, preferably a familiar idiom or engineering term, such as `no-gold-plating`.
  - A verb-like name is fine when it reads well, such as `safe-delete`.
  - A knowledge skill about one subject can take the subject's name, such as `incidents`.
  - Avoid acronyms and generic labels, such as `mvp-code`.
- Name a skill that changes a skill of another plugin as the `override-skills` repository skill says.
