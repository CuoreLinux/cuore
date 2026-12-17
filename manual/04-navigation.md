# Navigation

Everything in Cuore can be done from the keyboard. `Super + Space` opens the Cuore menu, which reaches nearly everything: apps, settings, installing and removing software, screenshots, and the system menu.

The quickest way, though, is a hotkey. The terminal opens with `Super + Return`, and the apps you chose during installation have their own (a browser on `Super + Shift + Return`, a file manager on `Super + Shift + F`, and so on; `Super + K` lists every one). Open a terminal, then a second one, and the two windows share the screen side by side: that's Hyprland's tiling.

`Super + J` stacks them on top of each other instead; press it again to put them back side by side. `Super + Shift + Arrow` swaps the active window with its neighbour. Open a third and a fourth terminal and the screen keeps dividing, so every window stays visible. `Super + T` lets the active window float above the others, and takes it back into the tiling.

`Super + Arrow` moves focus to the window in that direction, and the pointer follows to its center.

`Super + Shift + 2` moves the active window to the second workspace, and `Super + Shift + 1` moves it back. `Super + Shift + Alt + 2` moves it without following it there.

To go back to the workspace you were on before, tap `Super + Tab`; tap it again to flip back. To see all your workspaces at once, hold `Super` and press `Tab`. Each workspace shows up as a card with its windows inside, the one you're on first (marked _Current_) and the rest in the order you last visited them. Press `Tab` again (still holding `Super`) to move along, or `Shift + Tab` to go back, and let go of `Super` to switch. On a touchpad, swiping up with three fingers shows the same overview, where you can click a workspace or a window to go there; swipe down with three fingers to close it.

To change workspace by swiping three fingers left or right, switch on _Trigger > Toggle > Workspace Swipe_ in the Cuore menu. On the touchpad, content follows your fingers (natural scrolling); switch off _Trigger > Toggle > Natural Scrolling_ to scroll the other way. The scroll wheel is not affected. A tick shows which switches are on.

With a mouse: hold `Super` and drag a window with the left button to move it, or with the right button to resize it.

`Super + W` closes a window, and `Ctrl + Alt + Delete` closes them all.

`Super + F` makes a window full screen, `Super + Alt + F` full width while keeping the top bar, and `Super + Ctrl + F` full screen inside its own window, which suits a video in a browser tab.

### Dwindle vs scrolling layout

Cuore's default layout is called dwindle. It keeps every window on a workspace visible at once, making them smaller as more open.

The scrolling layout lines windows up side by side instead, carrying on past the edge of the screen. `Super + L` switches the current workspace to it, and back.

The choice is per workspace, and it sticks. So you can keep workspace 1 on dwindle for browsing and workspace 2 on scrolling for code, and they'll come back that way after a restart. (The same toggle is under _Trigger > Toggle > Workspace Layout_ in the Cuore menu).

If you wish to use the scrolling layout as the default, you can set that in `~/.config/hypr/looknfeel.lua`:

```lua
hl.config({
  general = {
    layout = "scrolling",
  },
})
```

### Grouping windows

Windows can be grouped using `Super + G`. Once you're in a group, every window you start while that's active will belong to the group. You can move between these grouped windows using `Super + Ctrl + Arrow Left/Right` or `Super + Alt + 1/2/3/4` to go directly to grouped window in order.

You can move a window out of the grouping with `Super + Alt + G` or disassemble the entire group by hitting `Super + G` again. Finally, you can move windows outside the group into it with `Super + Alt + Arrows`.

### Popping windows

You can pop a window out of its workspace allocation with `Super + O`. That'll pin it as a floating window that follows you on whatever workspace you go to. It suits a video player, for example.

### Scratchpad workspace

Finally, there's a special scratchpad workspace that overlays on whatever workspace you're currently on. You access what's on that using `Super + S` and you place windows there using `Super + Alt + S`.

It suits a terminal or a control you want to reach quickly without leaving the workspace you're on. To move a window off the scratchpad, send it to a workspace, for example with `Super + Shift + 1`.

### Give it time

Working this way takes a little getting used to. Whenever you forget a hotkey, `Super + K` shows them all, and the mouse still works everywhere.
