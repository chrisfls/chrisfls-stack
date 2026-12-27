---
name: clean-archived-threads
description: Use when asked which archived threads, sessions or conversations take space or are old, to star or protect one, or to delete them by hand or automatically. Never for a request to archive threads.
disable-model-invocation: true
metadata:
  owner: harnesses
  index: engineering
  index-trigger: when asked to review, star or delete threads or sessions that are already archived
---

# Clean archived threads

Show the user their archived threads, and delete only what they confirm. Archiving a thread is never consent to delete it.

Run `<this skill's folder>/../../scripts/archived-threads <app> <command>`, with the commands below. Its `--help` lists every option. "Clean archived threads" in [[skill:harnesses]] gives `<app>`, or says that your harness has none. When the user names another app, use the entry of that one.

It covers the threads the app keeps on this machine, or in its account.

Where the entry names `--all`, `list`, `star` and `delete` take it to cover threads that are not archived too, but none in use. Use it at once when the user asks for those or says they archived none. Offer it when the list is empty. Say that it lists threads they never archived.

## Review

- Run `list --sort size`, or `--sort age`, with `--older-than 30` or `--larger-than 20MB` to narrow it, and `--html <temporary file>.html` for a page where the user picks threads.
- Show the page as "Show the user a page" in [[skill:harnesses]] says, without repeating its rows. Where no page can be shown, give a table of title, dates, age, size and star.
- Point out the largest and the oldest threads.
- Repeat what the last line of `list` says about the size and about what stays after a deletion. Never call the size the disk space that a deletion frees.

## Star

- `star <id>` protects a thread from every deletion by this script, and `unstar <id>` ends that. The app does not show the star, and its own delete button ignores it.
- Unstar a thread only when the user names it, never to make a deletion go through.

## Delete

1. Run `delete <id>...`, or `delete` with filters, such as `delete --older-than 30`. It changes nothing, and prints a preview and a code.
2. Show the user the whole preview: each thread, the total, what is kept and why, and each line that starts with `!`. Say that the deletion is permanent and keeps no copy. Then ask them to confirm.
   - A request to clean up, made before they saw the preview, is not the confirmation.
3. After they confirm that preview, run the same command with `--confirm <code>`. When it says the threads changed, start again from step 1.
4. Report what was deleted, and what was kept and why.

- Offer no backup unasked: a thread may hold data that no backup may keep.
- Never delete by changing the app's database or files yourself.

## Automatic deletion

It is off by default. Set it up only when the user asks for it.

1. Run `auto set --older-than <days>`, `--larger-than <size>`, or both, which must then both hold. It saves nothing yet.
2. Show the rule and its preview, and say that each later run deletes what matches without asking. Save it with `--confirm <code>` only after the user confirms.
3. The rule runs only when something calls `auto run`. Offer a daily scheduled job with the script's full path, and add it only when they agree.

`auto` shows the rule and what it matches now. `auto off` stops it.
