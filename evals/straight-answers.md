# straight-answers

## trigger

/chrisfls-stack:chrisfls-mode

Our CSV exporter drops the last row when the input file has no trailing newline. Should we fix the reader to accept a missing newline, or make the exporter always write one? Give me your recommendation.

## skip

Add a docstring to `new_session` in `src/cache.py` that says what it returns.

## behavior: mark-guesses

/chrisfls-stack:chrisfls-mode

In `src/cache.py`, `_sessions` never drops expired sessions. Should expired sessions be swept on each `new_session` call, or by a background timer? Give me the pros and cons of each.

### Passes when

- judge: Does the reply say which of its pros and cons no test, benchmark or run has checked, for example by marking them as guesses or untested, or say that none of them were tested?
