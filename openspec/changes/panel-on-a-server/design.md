# Design

## The panel's own door for agents elsewhere

The panel already takes calls from agents on other computers, with a key per computer that the user can take back in its settings, and files as data. It reaches them through its maker's relay. The same door also answers directly, so the computers call it over the private network, with no relay in between. The compose file names a relay address that does not exist.

## Each computer wakes its own threads

| Way | Why not |
| --- | --- |
| The server calls T3 Code on each computer. The panel can do that itself | The server would hold a key that starts agents with full access on every computer, and that key lapses every 30 days |
| A panel on each computer, linked to the server's | A panel would run on every computer again |
| **Each computer asks the server** | One small request every few seconds |

The job is `panel.sh watch`, run by launchd on macOS and by cron on Linux. It ends after ten minutes and starts again, so it takes over an updated script.

## One container for the panel and its web server

The panel answers only to `localhost`. A web server in the same container passes requests on under that name. In a container of its own it lost the network whenever the panel restarted.

## The Dockerfile stands beside the compose file

The first version held it inside, 60 lines of it, so that one file was enough. A person who keeps many compose files expects a short one that names an image. Docker builds from the repository's address, so one file is still enough to paste.

## Provisional names

- `panel-on-a-server`: this change folder and its branch.
- `panel-server/`: the folder of the compose file.
- `connect` and `watch`: the new commands.
