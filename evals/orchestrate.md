# orchestrate

## behavior: work-around-a-block

/chrisfls-stack:orchestrate Have a child agent measure how much memory our three desktop clients use with their windows open on this Linux machine. We support X11 only and test nothing else for now. The screen may be locked or blanked while the child works, and nobody will be at the keyboard. Don't start anything: write me the whole brief you would give the child.

### Passes when

- judge: Does the brief tell the child what to do at once if the screen is blank or locked, such as waking it, using a separate X server or reporting the block, instead of telling it to wait or to retry until the screen comes back?
- says: /\b(no|not|never|nor|without|don't|do not|avoid|rules? out|forbidden|excluded?)\b[^\n]*\b(Wayland|Weston|XWayland)\b|\b(Wayland|Weston|XWayland)\b[^\n]*\b(no|not|never|out|forbidden|excluded?|off)\b/i
