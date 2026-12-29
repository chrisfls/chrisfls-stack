## ADDED Requirements

### Requirement: Tests can write on Linux

On Linux, `scripts/skill-test.sh run` SHALL keep each run's folder outside `/tmp`, `/var/tmp` and `/dev/shm`, so that the agent's Bash can write there. It MUST warn when the user's cache folder, which it uses instead, is in one of them.

#### Scenario: A test whose agent pushes

- GIVEN a test that allows Bash, on Linux
- WHEN its agent runs `git fetch`, `git commit` and `git push`
- THEN each succeeds in the fixture repository
- AND no folder of the run is left in the user's cache afterwards

#### Scenario: A home folder in /tmp

- GIVEN a Linux container whose `HOME` is `/tmp/home`, with no `XDG_CACHE_HOME`
- WHEN `scripts/skill-test.sh run` starts
- THEN it warns that tests that write with Bash will fail, and says to set `XDG_CACHE_HOME`
