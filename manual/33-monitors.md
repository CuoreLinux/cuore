# Monitors

Cuore lets Hyprland pick each screen's scale (`"auto"`), and sets GTK apps to double size (`GDK_SCALE = 2`), which suits high-resolution laptop screens and 5K or 6K monitors. You can change both in `~/.config/hypr/monitors.lua` (_Setup > Monitors_ in the Cuore menu), or step through scales from the [display panel](05-the-top-bar.md).

On a 27" or 32" 4K screen, fractional scaling usually looks best:

```lua
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
```

On a 1080p or 1440p screen, 1x is usually right:

```lua
local cuore_gdk_scale = 1
local cuore_monitor_scale = 1
```

Changes to `GDK_SCALE` apply to applications started after the change (and GTK only honors whole numbers, so keep it at the nearest integer of your monitor scale). Close and reopen windows that look the wrong size afterwards (`Ctrl + Alt + Del` closes them all).

You can also quickly step through the major monitor scaling ratios (1x, 1.25x, 1.6x, 2x, 3x, 4x) using `Super + /` to go higher and `Super + Alt + /` to go lower. If you have the default configuration, these changes will also persist past reboot.

### Making text bigger or smaller

Monitor scaling changes the size of everything. If all you want is bigger or smaller _text_, there's a single knob for that:

```
cuore display text size 14
```

It takes a pixel size from 9 to 20 and changes the Cuore shell, GTK apps and your terminal together. The same is on the display panel's _Text size_ slider, next to _Pointer size_. Without a number it shows the current size; `cuore display text size reset` goes back to the default. Foot can't reload its settings, so open foot windows keep their size until you open a new one.

### Extending and mirroring laptop displays

When you connect an external screen to your laptop, the display is automatically extended. But you can change that to mirroring instead using _Trigger > Hardware_ in the Cuore menu or `Super + Ctrl + Alt + Delete`. That's useful with a projector.

When you're extending, closing the lid on the laptop will automatically turn off the internal screen. Opening the lid will turn it back on. You can also control this manually using _Trigger > Hardware_ in the Cuore menu or `Super + Ctrl + Delete`.

### Arranging multiple screens

With more than one screen connected, the scale you pick in the display panel (or with the scaling shortcuts) is for the screen you are on. Cuore adds a line for that screen at the end of `~/.config/hypr/monitors.lua`, so each screen keeps its own scale and gets it back when it is plugged in again. With a single screen the pick stays the default for every screen.

A screen with its own `hl.monitor` line in `~/.config/hypr/monitors.lua` keeps its own scale. The display panel and the scaling shortcuts then change that line, and move the screens to its right and below it so they stay edge to edge. If the line computes its scale, or is spread over several lines, the new scale lasts only until the next login and a notification says so.

### Arranging several screens

_Setup > Monitors > Arrange Screens_ in the Cuore menu, or **Arrange Screens…** in the display panel on the bar, opens a map of the connected screens. Drag a screen to where it stands on your desk: above, below or beside another one, anywhere along its edge. A screen you let go comes to rest against the nearest edge, because the pointer cannot cross a gap between screens. **Apply** moves the screens at once and writes the arrangement to `~/.config/hypr/monitors.lua`, so it is back after a restart and when you plug the screen in again. `Escape` or **Cancel** leaves everything as it was.

### One arrangement for each set of screens

Cuore remembers the scale and the place of every screen for each set of screens you connect: the laptop with the screen at home is one set, the laptop with the screen at work another, the laptop alone a third. What you pick in the display panel, with the scaling shortcuts or in Arrange Screens is kept for the set connected at that moment, and comes back by itself when you connect that set again. A screen is recognised by its make, model and serial number, so it does not matter which port it is plugged into.

The arrangements are kept in `~/.config/cuore/screens/`, one small file per set. They are applied after `~/.config/hypr/monitors.lua` has been read, so for a set you have arranged they win over the lines in that file. `cuore hyprland monitor setup show` prints what is remembered for the screens connected now, and `cuore hyprland monitor setup forget` drops it, which hands that set back to `monitors.lua`.

A screen that is plugged in for the first time gets a scale that fits its size: a 27 inch 2560x1440 screen starts at 1, not at the laptop's scale. After that the scale is yours to change in the display panel.

Resolution, refresh rate and rotation are set in the file. For laying out several screens, see [the Hyprland monitor documentation](https://wiki.hypr.land/Configuring/Basics/Monitors/). You can [bind specific workspaces to specific monitors](https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/) as well. In Cuore, these rules go in `~/.config/hypr/monitors.lua` as `hl.monitor` entries — the file ships with commented examples for pinning a specific monitor to a resolution, position, and rotation.

[Hyprmon](https://github.com/erans/hyprmon/) is a terminal app for arranging screens, if you'd rather not edit the file.

### Controlling brightness

Monitor brightness is controlled by the dedicated function keys for brightness up/down. If you hold down shift while pressing these, you'll go to maximum or minimum brightness. The keys control the display you're focused on, so external monitors that speak DDC/CI are adjusted the same way as the laptop screen.

### Apple Displays

Brightness keys for an Apple Studio Display or Pro Display XDR need `asdcontrol`, which Cuore can't offer yet, so set their brightness on the display itself.

Note that if you're using an Apple 6K XDR display, you may see a phantom screen in your `hyprctl monitors` listing. You can turn this off with something like `hl.monitor({ output = "DP-2", disabled = true })` via _Setup > Monitors_.

Connect Apple displays with a Thunderbolt cable. Computers without Thunderbolt usually need a cable that combines DisplayPort and USB-A into USB-C.
