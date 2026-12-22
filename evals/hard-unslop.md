---
fixture: none
---

# hard-unslop

## behavior: what-editor-users-know

/chrisfls-stack:hard-unslop Correct the text of this help window and status line. They belong to a plugin for a game's map editor, and their readers use that editor every day. Give me only the corrected text:

> **Place:** Click the map to place the tiles you picked. Hold Shift to ignore the grid.
>
> **Group:** Select two or more objects and press Ctrl+G to move them as one.
>
> **Blocked:** Save the project (Ctrl+S) to update the game. Each save also gives region 19 to the blocked cells.
>
> **Status line, while there are unsaved changes:** Save to update the game

### Passes when

- not says: /^(?!.*\b(cut|dropped|removed?|already)\b).*\bupdates? the game/im
- says: /region[^\n]*\b19\b/i
- says: /Ctrl\+G/i
- says: /Shift/

## behavior: what-beginners-need

/chrisfls-stack:hard-unslop Correct the text of this getting-started page. It belongs to a plugin for a game's map editor, and its readers have never used that editor or made a game before. Give me only the corrected text:

> **Place:** Click the map to place the tiles you picked. Hold Shift to ignore the grid.
>
> **Blocked:** Save the project (Ctrl+S) to update the game. Each save also gives region 19 to the blocked cells.

### Passes when

- says: /\b(Ctrl|Control)\+S\b/i
- says: /\bgame\b/i
- says: /region[^\n]*\b19\b/i
