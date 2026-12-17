# Dotfiles

Cuore is primarily configured through the so-called dotfiles that live in `~/.config`. Those are yours to change. The files in `/usr/share/cuore` belong to Cuore and are replaced by updates, so to change something set there, override it in `~/.config`.

The key configs can be edited straight from the Cuore menu (`Super + Space`), like _Setup > Monitors_, _Setup > Keybindings_, _Setup > Input_, and _Setup > Config > [file]_. Done this way, whatever needs restarting restarts when you close the editor (your default editor, set under _Setup > Defaults > Editor_).

Here's a list of the key files in `~/.config` and what they control:

| File                  | Purpose              |
| ----------------------- | --------------------- |
| `~/.config/hypr/hyprland.lua` | The main Hyprland config. Loads the Cuore defaults plus your override files below. [Learn more about Hyprland configs](https://wiki.hypr.land/Configuring/).  |
| `~/.config/hypr/bindings.lua` | Your own keybindings and overrides of the defaults. |
| `~/.config/hypr/monitors.lua` | Controls your monitors, resolution, and position. |
| `~/.config/hypr/input.lua` | Controls your keyboard layout, mouse, and trackpad settings. |
| `~/.config/hypr/looknfeel.lua` | Controls gaps, borders, animations, and the rest of the look. |
| `~/.config/hypr/autostart.lua` | Controls extra processes started with the session. |
| `~/.config/cuore/shell.json` | Controls the Cuore shell: bar position, layout, and widgets, plus screensaver, lock, and idle timings. |
| `~/.config/foot/foot.ini` (or Alacritty's, Ghostty's, Kitty's) | Controls your terminal. |
| `~/.XCompose` | Defines your quick-access emoji and name/email autocomplete. Make sure to run `cuore-restart-xcompose` after making changes. |

If you change a lot, keep a backup of these files, for example in a git repository managed with [GNU Stow](https://www.gnu.org/software/stow/).

### Starting your own apps with the session

If you want something to run every time you log in — a sync daemon, a chat app, your own script — put it in `~/.config/hypr/autostart.lua`:

```lua
o.launch_on_start("my-service")
```

That starts the command as part of the session, so it's properly cleaned up when you log out again.

### Running scripts on system events

Cuore fires hooks at a handful of moments, and you can hang your own scripts off them. They live in `~/.config/cuore/hooks/<event>.d/`, one directory per event, and every executable file in there runs when the event happens:

| Event | When it runs |
| ----- | ------------ |
| `post-boot` | Right after the desktop has started |
| `post-update` | At the end of `cuore update`, after all package work; sudo asks for the password again here |
| `pre-refresh-pacman` | Before `cuore refresh pacman` re-syncs the package config |
| `theme-set` | After a theme change (theme name in `$1`) |
| `font-set` | After a font change (font name in `$1`) |
| `battery-low` | When the battery gets low (percentage in `$1`) |

Each of those directories already holds a `.sample` file showing the shape of a hook — drop the `.sample` from the name to put it to work. To install a script you've written elsewhere, use `cuore hook install post-boot ~/my-hook`, which copies it in and makes it executable.

### Adding your own menu entries

The Cuore menu (`Super + Space`) can be extended with your own rows by editing `~/.config/cuore/extensions/cuore-menu.jsonc`. Entries are keyed by a dotted id, and the id is what places them in the tree, so `personal` shows up on the root menu and `personal.notes` shows up inside it:

```jsonc
"personal": {"icon":"","label":"Personal"},
"personal.notes": {"icon":"󰎞","label":"Notes","action":"cuore-launch-editor ~/notes"},
```

Reuse an existing id and you override that row instead of adding a new one. The file ships with all the available fields documented as comments.

### Adding your own shell exports, functions, and aliases

Cuore comes with aliases and functions, and you can add your own aliases, functions and exports in `~/.bashrc`. Updates never overwrite it, and it's also where to change Cuore's defaults.

### Changing internal Cuore files

It's your computer, but changes made directly in `/usr/share/cuore` are lost at the next update, because those files belong to the Cuore package. Override defaults in `~/.config` instead.

Nearly everything can be changed that way, like the keybindings. For example, to give `Super + Shift + O` to [Joplin](https://joplinapp.org/) (installed with `cuore-pkg-add joplin-bin`) instead of Obsidian, edit `~/.config/hypr/bindings.lua`:

```
hl.unbind("SUPER + SHIFT + O")
o.bind("SUPER + SHIFT + O", "Joplin", "joplin-desktop")
```

To work on Cuore's own files, switch to the dev channel under _Update > Channel > Dev_. It links Cuore to a git checkout of the source in `~/cuore`, which you can change freely.

### Resetting any changes

To put configurations back to Cuore's defaults, use _Update > Config_ in the Cuore menu. Or by running `cuore reinstall configs` to reset everything.
