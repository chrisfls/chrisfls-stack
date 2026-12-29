# Pull requests

## The body

- Read `.github/pull_request_template.md` and fill it in as its comments say, then apply `hard-unslop` to the body. Keep the emojis, headings and tables the template sets.
- Link each pending decision to the lines it needs read in the Files changed tab, `https://github.com/<owner>/<repo>/pull/<number>/files#diff-<hash>R<first>-R<last>`. `<hash>` is the output of `printf %s <path> | shasum -a 256`, and the lines are numbers in the new file.
- Leave a conflict on the context count of `README.md` out of the body, both as a risk and as a step after merging, and do not say that you left it out. Whoever hits it reruns the script, as `AGENTS.md` says.
- The body carries no skill-test results.
- After you or a subagent push to an open pull request, reread its title and body, and correct in the same turn what the push made untrue, such as a title that names a design the review replaced.

## Draft or ready

The maintainer reviews and decides in the pull request, so it shows the work as it stands and what waits on them. Be eager with commits, pushes and the draft state, which cost little, and lazy with test runs and comparison pages, which cost time.

- Open the pull request as a draft once the change has its first commit, and push each commit as soon as it is made.
- List under "Pending decisions" in the body each choice that waits on the maintainer: the options you are unsure between, each with what it changes. Never list a request to approve the change, even one the maintainer made: reviewing the pull request is that approval. Meanwhile go on with the option you recommend. Once the maintainer decides in a comment, apply the decision and remove it from the list.
- Mark it ready as soon as its tests have run, with each failure fixed or listed as a pending decision. Pending decisions never keep it a draft, because the maintainer reviews only pull requests marked ready. Mark it draft again as soon as a change needs a test rerun or a page update, until that is done.
- Once it is ready, watch it as [[skill:harnesses]] says, and do what its merge leaves to do, such as moving a submodule's pointer.
- Run a test once no pending decision could change what it tests, and rerun it only after a change to what it tests.
- When options or distinctions are hard to tell apart in text, you may publish a page that compares them, such as a Claude artifact, and link it in the pull request. Update it only when a change alters what it shows.
- Once the tests have run and `evals.jsonl` is pushed, run `scripts/skill-test.sh comment <PR>`, which posts a new comment with the cases run since your last one. Never edit an earlier one: together they show how the results changed.
