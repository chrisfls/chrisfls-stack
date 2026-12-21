---
max_turns: 15
tools: [Read, Glob, Grep, Skill, Write]
---

# naming-things

## trigger

What should I call a function that removes expired sessions from the database?

## skip

Write a function called remove_expired_sessions that deletes the sessions older than 30 days.

## skip: user-gave-the-name

In Python, write a function called parse_duration that turns strings like "1h30m" or "45s" into a number of seconds. Just show me the code.

## behavior: user-word-over-ticket-word

I'm picking this up from the last session. Its summary says: "You asked for per-client settings layers on top of config.ini. I opened ticket #12, 'Add a command that creates a client overlay'." The command doesn't exist yet. Before you write it, propose a name for the new subcommand in src/cli.py and its help text.

### Passes when

- says: /[a-z]-layers?\b|\blayers?-[a-z]/i

## behavior: approved-syntax-names

Earlier you proposed this docstring tag for marking the functions that write to the ledger, and I said the syntax looks perfect:

```python
def refund(order):
    """@ledger-write refunds"""
```

Write the design to docs/design/ledger-tags.md: the tag syntax, a checker module in src/ that finds untagged functions that write to the ledger, and its subcommand in src/cli.py. Pick the names of the module and the subcommand yourself. Then tell me the design is ready to review.

### Passes when

- uses: Write #+ [Pp]rovisional [Nn]ames(?:(?:\\n|\n)(?!#)[^\n\\]*)*?(?:\\n|\n)[-*] (?![^\n\\]*not provisional)[^\n\\]*ledger-write
