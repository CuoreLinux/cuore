# Unified Clipboard & History

On most Linux desktops you copy and paste with `Ctrl + Shift + C/V` in the terminal and `Ctrl + C/V` everywhere else, which takes getting used to, as does Ctrl in place of Cmd if you come from a Mac.

Cuore has clipboard hotkeys that work the same almost everywhere:

| Hotkey | Command |
| ------- | ----------- |
| Super + C | Copy |
| Super + X | Cut |
| Super + V | Paste |
| Super + Ctrl + V | Clipboard history |

_Note that most agent harnesses will use `Ctrl + V` for pasting images, but `Super + V` for pasting text._

### Clipboard history

The Cuore shell keeps a history of what you copy, text and images both. `Super + Ctrl + V` opens it; pick an entry with Return and it goes back on the clipboard, ready to paste with `Super + V`. Type to search the history.

