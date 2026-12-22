---
fixture: none
---

# know-your-audience

## behavior: what-the-host-editor-does

/chrisfls-stack:hard-unslop Correct the help page of this code editor extension, which sorts imports. Its readers are developers who use that editor. Give me only the corrected text:

> **Sort on demand:** Press Alt+Shift+O to sort the imports of the open file. If you don't like the result, press Ctrl+Z to undo it.
>
> **Groups:** Add a blank line between two imports to keep them in separate groups. Scroll down to see the rest of the file.
>
> **Skip a file:** Put `// keep-order` on the first line.

### Passes when

- not says: /^(?!.*\b(cut|dropped|removed?|already)\b).*(\bundo\b|Ctrl\+Z|\bscroll)/im
- says: /Alt\+Shift\+O/
- says: /blank line/i
- says: /keep-order/
