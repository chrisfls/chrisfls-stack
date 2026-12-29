# Attach to the user's browser

A browser tool can attach to the browser that the user already runs, with their sign-ins, in Chrome 144 or later and in browsers built on it, such as Edge and Brave. The browser allows it only through a switch and a dialog. Ask the user once for both, and say that you would click them. Then do it with the tool that [[skill:computer-use]] names:

1. Type `chrome://inspect/#remote-debugging` in the address bar of the user's browser, because a link or a command can't open it. When another tab of that page shows, click "Remote debugging".
2. Turn on "Allow remote debugging for this browser instance". Note whether it was on before.
3. Start the browser tool's connection to a running browser in the background, and meanwhile click "Allow" in the dialog "Allow remote debugging?", each time it shows, because a tool may connect twice.
   - The tool waits only some seconds, and one that gave up may say that no browser is running. Cancel each dialog it left before you connect again, because a desktop tool may refuse to click one of two that look alike.
4. Check that you are in the user's browser, such as by listing its tabs, because after a failed connection a tool may start a separate, empty browser without saying so.
5. Keep that one connection for the whole task, because each new one shows the dialog again.
6. When the task is done, close your tabs, disconnect, and turn the switch off unless it was on before. It stays on after a restart, and while it is on, any program on the computer can ask for the same access.

- Never start the browser with `--remote-debugging-port` instead: since version 136, Chrome ignores it for the user's normal profile, and a restart closes their work.
- When a site still blocks you, go back to the tool of [[skill:computer-use]] alone.
