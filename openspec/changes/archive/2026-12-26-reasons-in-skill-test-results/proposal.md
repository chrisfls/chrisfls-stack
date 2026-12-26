# Say why each failing skill test case failed

## Why

Issue #142 asks that skill-test results say why a case failed, or came out worse than its baseline, in a short prose note. The comment so far gave numbers only, so a reader could see that a case failed but not how.

## What changes

- Each result line of a case with a failing run carries `why`: one short phrase for each grader that failed in its runs, at most two, such as the judge's criterion it voted no on, or the text and pattern a grader did not match.
- The comment gives each row that is ❌, ⚠️ or ➖ one line of prose from its `why`, under the table, for that case alone.
- A row that is ✅ gets no line.
- The check's failure line is unchanged.

## Impact

- Changes the capability `skill-tests`. See the delta.
- Result lines written before this change hold no `why`, so their rows show no line.
- Nothing runs a model in the tests. A live run of `skill-test.sh run` will write `why` for the first time.
