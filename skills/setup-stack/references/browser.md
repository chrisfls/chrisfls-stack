# The user's browser

The answers hold for this computer only, because each one has its own browsers and sign-ins. Say so, with its name, and that the user can run this command on their other computers too. First look at which browsers are installed here, and offer those.

1. Which browser do they use here, for a task that needs their own sign-ins? The default is to set none, and needs no file: an agent then looks at which browsers the computer has.
2. Do they want to add notes? Such as a site they open in another browser, a browser profile to use, or a site to stay out of. No is the default.

Write the answers to `browser-use.md` in the folder `${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack}`, with the notes in the user's words. Change only these two items, and keep what else the file holds:

```markdown
- Browser: Firefox
- Notes:
  - The bank's site: in Chrome, in the profile "Home".
```

- Never put a password, code or key there.
- Writing it needs no second approval, because the user just gave each answer.
- Then run `skill-config.sh browser-use`, and check that it prints both. Tell the user the file's path, and that they can edit it themselves.
