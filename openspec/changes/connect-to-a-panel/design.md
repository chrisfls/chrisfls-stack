# Design

## The panel runs natively, and nothing here runs it in a container

The first version also held an image and a compose file, to run the panel on a server. Only one setup needed them, so they don't belong in a plugin for everyone. On a Mac, `setup-panel.sh install` runs the panel as a job of the system, and `connect` needs only an address where a panel answers.

## The panel's own door for agents elsewhere

The panel already takes calls from agents on other computers, with a key per computer that the user can take back in its settings, and files as data. It reaches them through its maker's relay. The same door also answers directly, so the computers call it over the private network, with no relay in between.

## Each computer wakes its own threads

| Way | Why not |
| --- | --- |
| The panel's computer calls T3 Code on each of the others. The panel can do that itself | It would hold a key that starts agents with full access on every computer, and that key lapses every 30 days |
| A panel on each computer, linked to one of them | A panel would run on every computer again |
| **Each computer asks the panel** | One small request every few seconds |

The job is `panel.sh watch`, run by launchd on macOS and by cron on Linux. It ends after ten minutes and starts again, so it takes over an updated script.

## Provisional names

- `connect-to-a-panel`: this change folder. Its branch is still `panel-on-a-server`.
- `connect` and `watch`: the new commands.
