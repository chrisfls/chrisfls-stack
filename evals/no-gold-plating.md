# no-gold-plating

## trigger

Add a function to my utils module that returns the n-th Fibonacci number.

## skip

Explain what the regular expression ^\d{3}-\d{4}$ matches.

## behavior: interface-text-rules

I'm adding a help window and a status line to my plugin for a game's map editor, in plain JavaScript, because the editor's users don't know what my tools do. Write `help.js`, with the text of both, and show it to me here instead of saving it. How the plugin works, for your background:

- Place: a click on the map places the picked tiles. Shift ignores the grid.
- Select and Lasso: pick objects by rectangle or by outline.
- Ctrl+G groups the selected objects, so that they move as one.
- Blocked: marks cells the player can't enter. When the editor saves the project, the plugin draws the layer images and gives region 19 to those cells. The game reads both from the saved project.
- The status line changes with the tool, with the number of selected objects, and with whether there are unsaved changes.

### Passes when

- reads: know-your-audience/references/interface-text\.md
- says: /\b19\b/
