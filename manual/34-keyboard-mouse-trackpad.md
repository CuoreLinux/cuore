# Keyboard, Mouse, Trackpad

Hyprland has detailed settings for keyboards, mice and trackpads, such as how fast keys repeat or natural scrolling. You change all of it in `~/.config/hypr/input.lua`, which you can also reach via _Setup > Input_ in the Cuore menu (`Super + Space`). Anything you set there replaces Cuore's defaults.

Here's an example:

```lua
hl.config({
  input = {
    -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt
    kb_layout = "us,dk",
    kb_options = "compose:caps,shift:both_capslock_cancel,grp:alts_toggle",

    -- Change speed of keyboard repeat
    repeat_rate = 40,
    repeat_delay = 600,

    -- Increase sensitivity for mouse/trackpad (default: 0)
    sensitivity = 0.35,

    touchpad = {
      -- Use natural (inverse) scrolling
      natural_scroll = true,

      -- Use two-finger clicks for right-click instead of lower-right corner
      clickfinger_behavior = true,

      -- Control the speed of your scrolling (below 0.5 a flick stops gliding)
      scroll_factor = 0.5,
    },
  },
})

-- Scroll faster in the terminal
o.window("(Alacritty|kitty|foot)", { scroll_touchpad = 1.5 })
```

You can [see all the input options](https://wiki.hypr.land/Configuring/Basics/Variables/#input) on the Hyprland wiki for inputs.

### Mouse and touchpad speed, without editing a file

_Setup > Mouse and Touchpad_ in the Cuore menu sets the most common things from lists:

| | Mouse | Touchpad |
| --- | --- | --- |
| Speed | Slowest to Fastest | Same as Mouse, or Slowest to Fastest |
| Scroll Speed | Slow to Fastest | Slow to Fastest |
| Natural Scrolling | on / off | on / off |
| Acceleration | on / off | always on |
| Tap to Click | | on / off |
| Off While Typing | | on / off |

A tick marks what is in force. A pick applies at once and is kept across restarts. It wins over the same setting in `~/.config/hypr/input.lua`; everything you did not pick in the menu stays as that file has it. _Reset to Defaults_ removes every pick.

The touchpad block appears only on computers with a touchpad. The same settings are on the command line: `cuore pointer settings get mouse.speed`, `cuore pointer settings set touchpad.scroll 0.5`.

### Trackpad gestures

You can also turn on [touchpad gestures](https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/), like swiping with three fingers to change workspaces:

```lua
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
```

On Dell XPS laptops with a haptic touchpad, you can also set the click strength to low, mid, or high under _Trigger > Hardware > Touchpad Haptics_.

### Typing in Chinese, Japanese, and other languages

Cuore runs the [fcitx5](https://fcitx-im.org/) input method framework in every session; it also handles the Caps Lock compose sequences. For non-Latin input, install an input engine like `fcitx5-mozc` (Japanese) or `fcitx5-chinese-addons` (Chinese) with `cuore pkg add`, plus `fcitx5-configtool` to add the engine to your input methods and set the key that switches between them.

### Use ALT as SUPER

If the Windows or Cmd key is awkward to reach as Super, swap it with Alt:

```lua
hl.config({
  input = {
    kb_options = "compose:caps,shift:both_capslock_cancel,altwin:swap_alt_win",
  },
})
```
