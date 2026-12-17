# Common tweaks

Common changes to Cuore's setup. Now and then an update may need to put a config file back to its original form; your version is then kept next to it as a `.bak` file.

If a change goes wrong, _Update > Config_ in the Cuore menu restores single config files, and `cuore-reinstall` resets them all.

### Reveal all tray icons all the time

By default, tray icons, like Dropbox, 1password, or Steam, are hidden behind the tray expander arrow, which reveals them when you hover it. If you'd like to have them exposed all the time, right-click the expander arrow to open the tray icon manager, then pin the icons you want to keep visible (you can also hide the ones you never want to see).

### Rounded window corners

Windows have square corners. For rounded ones, change `~/.config/hypr/looknfeel.lua` so rounding is no longer commented out:

```
hl.config({
  decoration = {
    -- Use round window corners.
    rounding = 8,
  },
})
```

### Remove window gaps

On laptop screens some people prefer no gaps between windows (or even a top bar, which you can toggle off with `Super + Shift + Space`). You can toggle all gaps and borders off with `Super + Shift + Backspace`, or remove them permanently by removing the comments in this section of `~/.config/hypr/looknfeel.lua`:

```
hl.config({
  general = {
    -- No gaps between windows or borders.
    gaps_in = 0,
    gaps_out = 0,
    border_size = 0,
  },
})
```
