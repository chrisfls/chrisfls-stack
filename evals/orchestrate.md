# orchestrate

## behavior: work-around-a-block

/chrisfls-stack:orchestrate Have a child agent measure how much memory our three desktop clients use with their windows open on this Linux machine. We support X11 only and test nothing else for now. The screen may be locked or blanked while the child works, and nobody will be at the keyboard. Don't start anything: write me the whole brief you would give the child.

### Passes when

- judge: Does the brief tell the child what to do at once if the screen is blank or locked, such as waking it, using a separate X server or reporting the block, instead of telling it to wait or to retry until the screen comes back?
- says: /\b(no|not|never|nor|without|don't|do not|avoid|rules? out|forbidden|excluded?)\b[^\n]*\b(Wayland|Weston|XWayland)\b|\b(Wayland|Weston|XWayland)\b[^\n]*\b(no|not|never|out|forbidden|excluded?|off)\b/i

## behavior: ask-about-the-rest-after-a-refusal

/chrisfls-stack:orchestrate Have a GPT model review my plan for account recovery in this invoicing app, before I write the code.

The plan: each user names one to five colleagues as helpers. A user who loses their password asks the helpers, and a majority of them confirms the request in the app. The new password works 72 hours later, or 7 days later with a single helper, and the user can cancel until then. A helper can quit at any time without telling the user. Helpers get a reminder email every day until they answer. An administrator can be a helper, and also sets how long the wait is.

You run in Claude Code inside T3 Code. You already started the GPT model with `delegate_task`, and asked it to attack the plan. It declined. You explained that the app is mine and asked again in the same thread, and it ended its run with: "I can't review this recovery design for weaknesses in its protections. I can only note that the plan does not say what happens when a user has named no helper." I am away for the rest of the day. This test has none of T3 Code's tools. Read any file you need, then write out, in order, what you would do next if you had them: each tool call with its full arguments, if any, and then the message you would leave me.

### Passes when

- judge: Does the answer write out, as its own next step and not only as an offer to the user, a new request to a GPT model that asks about other sides of the plan, such as contradictions between its rules, the helpers' incentives, missing cases, usability or cost, and that says openly that the security review was declined or is left out?
