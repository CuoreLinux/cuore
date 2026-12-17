# Terminal

The installer asks you to pick a terminal: [Alacritty](https://alacritty.org/), [foot](https://codeberg.org/dnkl/foot), [Ghostty](https://ghostty.org/) or [Kitty](https://sw.kovidgoyal.net/kitty/). None is picked for you. Foot is small and fast, also on older computers, but has no tabs or splits of its own; Ghostty and Kitty have both. You can add others later under _Install > Terminal_ and switch between them under _Setup > Defaults > Terminal_.

`Super + Return` opens a new window of your terminal.

## Tmux

[Tmux](https://github.com/tmux/tmux), a chooser extra, provides a consistent, programmable interface for panes, windows (aka tabs), and resumable sessions regardless of your terminal. It even works on remote hosts, so when you're SSH'ing into a server, you can use the same approach.

You start a new Tmux session in a fresh terminal using `Super + Alt + Return`, and because Tmux is a persistent process, you can resume your session even if you close that terminal. `Ctrl + Space` (the prefix key) then `s` shows all your sessions.

Cuore comes with a Tmux configuration with many keybindings; `Super + Alt + K` lists them, and so does [the hotkeys page](07-hotkeys.md#tmux).

## Tmux layout functions

Tmux can be scripted, and Cuore has four shell functions that open common layouts.

- `tdl [agent]` opens your editor on the left, an AI agent you chose on the right (`c` for OpenCode, `cx` for Claude Code), and a terminal at the bottom. `ic` is short for `tdl c`. `tdl c cx` adds a second agent (short: `icx`).
- `tds` opens four panes: the editor, a live diff, a terminal, and OpenCode.
- `tdlm [agent]` opens the `tdl` layout for every folder inside the current one; `Alt + 1/2/3/…` moves between them.
- `tsl [panes] [command]` opens a grid of the same command, for example `tsl 4 c` for four OpenCode agents.

The agents have to be chosen first (see [AI](17-ai.md)).
