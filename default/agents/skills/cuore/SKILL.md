---
name: cuore
description: >
  REQUIRED for end-user customization of Linux desktop, window manager, or system config.
  Use when editing ~/.config/hypr/, ~/.config/cuore/,
  ~/.config/alacritty/, ~/.config/foot/, ~/.config/kitty/, or ~/.config/ghostty/.
  Triggers: Hyprland, window rules, animations, keybindings, monitors, gaps, borders,
  blur, opacity, cuore-shell, bar, terminal config, themes, background,
  night light, idle, lock screen, screenshots, reminders, layer rules, workspace
  settings, display config, and user-facing cuore commands. Excludes Cuore
  source development through `cuore dev link` workflows.
---

# Cuore Skill

Manage [Cuore](https://github.com/CuoreLinux/cuore) Linux systems - an Arch Linux distribution with Hyprland where every app is the user's choice.

This skill is for end-user customization on installed systems.
It is not for contributing to Cuore source code.

## When This Skill MUST Be Used

**ALWAYS invoke this skill for end-user requests involving ANY of these:**

- Editing ANY file in `~/.config/hypr/` (window rules, animations, keybindings, monitors, etc.)
- Editing `~/.config/cuore/shell.json` (status bar layout, widgets)
- Editing terminal configs (alacritty, foot, kitty, ghostty)
- Editing ANY file in `~/.config/cuore/`
- Window behavior, animations, opacity, blur, gaps, borders
- Layer rules, workspace settings, display/monitor configuration
- Themes, backgrounds, fonts, appearance changes
- User-facing `cuore` commands (`cuore theme ...`, `cuore refresh ...`, `cuore restart ...`, etc.)
- Screenshots, screen recording, reminders, night light, idle behavior, lock screen

**If you're about to edit a config file in ~/.config/ on this system, STOP and use this skill first.**

**Do NOT use this skill for Cuore development tasks** (editing the Cuore source tree, creating migrations, or running `cuore dev ...` workflows).

## Topic Guides

Deeper instructions for common areas live next to this file. Read the
matching guide before starting:

- [`hyprland.md`](hyprland.md) - keybindings, monitors, window rules, and other Hyprland config
- [`plugins.md`](plugins.md) - the Cuore shell: bar layout, widgets, plugins, idle behavior
- [`theming.md`](theming.md) - themes, backgrounds, and fonts
- [`hooks.md`](hooks.md) - automation hooks that run on system events
- [`capture.md`](capture.md) - screenshots, screen recordings, OCR text capture, and file sharing
- [`contributing.md`](contributing.md) - reporting Cuore bugs and submitting fixes upstream

## Critical Safety Rules

For privileged commands, follow the Privilege Escalation rules below: `sudo` when a terminal is available for the password prompt, `pkexec` when it is not. Do not wrap commands that already manage privilege elevation themselves.

**For end-user customization tasks, NEVER modify anything in `/usr/share/cuore/`** - but READING is safe and encouraged.

This directory is owned by the cuore package. Any local changes will be
overwritten on the next `cuore update`.

```
/usr/share/cuore/     # READ-ONLY - NEVER EDIT (reading is OK)
├── bin/                    # Command source (packaged binaries are on PATH)
├── config/                 # Default config templates
├── themes/                 # Stock themes
├── default/                # System defaults
├── shell/                  # Cuore shell source and defaults
├── migrations/             # Update migrations
└── install/                # Installation scripts
```

**Reading `/usr/share/cuore/` is SAFE and useful** - do it freely to:
- Understand how cuore commands work: `cuore theme set --help` or `cat $(which cuore-theme-set)`
- See default configs before customizing: `cat "$CUORE_PATH/config/cuore/shell.json"`
- Check stock theme files to copy for customization
- Reference default hyprland settings: `cat /usr/share/cuore/default/hypr/*`

**Always use these safe locations instead:**
- `~/.config/` - User configuration (safe to edit)
- `~/.config/cuore/themes/<custom-name>/` - Custom themes
- `~/.config/cuore/hooks/` - Custom automation hooks

If the request is to develop Cuore itself, this skill is out of scope. Follow repository development instructions instead of this skill.

## Privilege Escalation

For an interactive script or command run in a visible terminal, use `sudo` for
privileged work. Cuore may grant passwordless `sudo` access to particular
commands, and the terminal is the appropriate place to request a password
when one is needed.

Use `pkexec` only when the caller cannot interact with a terminal or cannot
enter a password there, such as a command launched by an agent or a graphical
background process. Do not replace `sudo` with `pkexec` merely because a
command changes system state.

## System Architecture

Cuore is built on:

| Component | Purpose | Config Location |
|-----------|---------|-----------------|
| **Arch Linux** | Base OS | `/etc/`, `~/.config/` |
| **Hyprland** | Wayland compositor/WM | `~/.config/hypr/` |
| **Cuore shell** | Status bar + notifications (Quickshell) | `~/.config/cuore/shell.json` |
| **Launcher/menus** | Quickshell menu | `~/.config/cuore/extensions/cuore-menu.jsonc` |
| **Alacritty/Foot/Kitty/Ghostty** | Terminals | `~/.config/<terminal>/` |
| **Cuore OSD** | On-screen display | Quickshell plugin |

## Command Discovery

Cuore ships a single `cuore` CLI that dispatches to all `cuore-*` binaries via `cuore <group> <action>`. Always prefer this form — it is self-documenting and stable. The underlying `cuore-*` binaries still exist on `PATH` and remain safe to read for source.

```bash
# List every documented command and its summary (--all includes hidden commands)
cuore commands

# Show the commands inside a group
cuore theme --help
cuore refresh --help
cuore restart --help

# Show help for a specific command (does not execute it)
cuore theme set --help

# Machine-readable listing (binary, route, summary, args, aliases)
cuore commands --json

# Read a command's source to understand it
cat $(which cuore-theme-set)
```

### Command Groups

Run `cuore --help` for the full list. The most common groups:

| Group | Purpose | Example |
|-------|---------|---------|
| `cuore refresh` | Reset config to defaults (backs up first) | `cuore refresh shell` |
| `cuore restart` | Restart a service/app | `cuore restart shell` |
| `cuore toggle` | Toggle feature on/off | `cuore toggle nightlight` |
| `cuore theme` | Theme management | `cuore theme set <name>` |
| `cuore bar` | Bar layout and widgets | `cuore bar move cuore.clock --section right` |
| `cuore plugin` | Manage/clone shell plugins | `cuore plugin clone cuore.clock` |
| `cuore hook` | Install automation hooks | `cuore hook install theme-set <script>` |
| `cuore install` | Install optional software / packages | `cuore install docker dbs` |
| `cuore launch` | Launch apps | `cuore launch browser` |
| `cuore capture` | Screenshots and recordings | `cuore capture screenshot` |
| `cuore reminder` | Desktop notification reminders | `cuore reminder 15 "Pickup Jack"` |
| `cuore pkg` | Package management | `cuore pkg add <pkg>` |
| `cuore setup` | Interactive setup wizards | `cuore setup security fingerprint` |
| `cuore update` | System updates | `cuore update` |

## Configuration Locations

Hyprland config lives in `~/.config/hypr/` — see [`hyprland.md`](hyprland.md).
The Cuore shell (bar, notifications, plugins, idle) is configured in
`~/.config/cuore/shell.json` — see [`plugins.md`](plugins.md).

### Terminals

```
~/.config/alacritty/alacritty.toml
~/.config/foot/foot.ini
~/.config/kitty/kitty.conf
~/.config/ghostty/config
```

**Command:** `cuore restart terminal`

### Other Configs

| App | Location |
|-----|----------|
| btop | `~/.config/btop/btop.conf` |
| fastfetch | `/etc/fastfetch/config.jsonc` default; `~/.config/fastfetch/config.jsonc` user override |
| lazygit | `~/.config/lazygit/config.yml` |
| starship | `~/.config/starship.toml` |
| git | `~/.config/git/config` |

## Safe Customization Patterns

### Edit User Config Directly

For simple changes, edit files in `~/.config/`:

```bash
# 1. Read current config
cat ~/.config/hypr/bindings.lua

# 2. Backup before changes
cp ~/.config/hypr/bindings.lua ~/.config/hypr/bindings.lua.bak.$(date +%s)

# 3. Make changes with Edit tool

# 4. Apply changes
# - Hyprland: auto-reloads on save, but MUST validate with `hyprctl reload` and `hyprctl configerrors`
# - Cuore shell: shell.json and user plugin code under ~/.config/cuore/plugins/ hot-reload on save
# - Menus/launcher: ~/.config/cuore/extensions/cuore-menu.jsonc hot-reloads on save
# - Terminals: apply with `cuore restart terminal` (reloads running terminals; foot picks changes up in new windows)
```

### Reset to Defaults -- ALWAYS SEEK USER CONFIRMATION BEFORE RUNNING

When customizations go wrong:

```bash
# Reset specific config (creates backup automatically)
cuore refresh shell
cuore refresh hyprland

# The refresh command:
# 1. Backs up current config with timestamp
# 2. Copies default from $CUORE_PATH/config/
# 3. Restarts the component where the refresh needs it (e.g. `refresh shell`)
```

## System Commands

```bash
cuore update                  # Full system update
cuore version                 # Show Cuore version
cuore debug --no-sudo --print # Debug info (ALWAYS use these flags)
cuore system lock             # Lock screen
cuore system shutdown         # Shutdown
cuore system reboot           # Reboot
```

**IMPORTANT:** Always run `cuore debug` with `--no-sudo --print` flags to avoid interactive sudo prompts that will hang the terminal.

## Troubleshooting

```bash
# Get debug information (ALWAYS use these flags to avoid interactive prompts)
cuore debug --no-sudo --print

# Reset specific config to defaults
cuore refresh <app>

# Refresh specific config file
# config-file path is relative to ~/.config/
# eg. `cuore refresh config hypr/hyprland.lua` will refresh ~/.config/hypr/hyprland.lua
cuore refresh config <config-file>

# Full reinstall of configs (nuclear option)
cuore reinstall
```

## Decision Framework

When user requests system changes:

1. **Is it a stock cuore command?** Use it directly
2. **Is it a config edit?** Edit in `~/.config/`, never `/usr/share/cuore/`
3. **Is it a theme customization?** Follow [`theming.md`](theming.md); create a NEW custom theme directory
4. **Is it automation?** Follow [`hooks.md`](hooks.md); use `cuore hook install` and the hook `.d` directories
5. **Is it a package install?** Use `cuore pkg add <pkgs...>` (or `cuore pkg aur add <pkgs...>` for AUR-only packages)
6. **Is it built-in shell/plugin code?** Follow [`plugins.md`](plugins.md); clone it with `cuore plugin clone`, never edit the packaged copy
7. **Unsure if command exists?** Run `cuore commands` (or `cuore <group> --help` for one group)

### Reminder Requests

When the user asks to set a reminder, use `cuore reminder <minutes> [message]` directly. Convert natural language durations to minutes and title-case short reminder labels when appropriate.

```bash
cuore reminder 15 "Pickup Jack"
cuore reminder 60 "Check laundry"
cuore reminder show
cuore reminder clear
```

## Out of Scope

This skill intentionally does not cover Cuore source development. Do not use this skill for:
- Editing files in `/usr/share/cuore/` (`bin/`, `config/`, `default/`, `shell/`, `themes/`, `migrations/`, etc.)
- Creating or editing migrations
- Running `cuore dev ...` commands

## Example Requests

- "Change my theme to laguna" -> `cuore theme set laguna`
- "Add a keybinding for Super+E to open file manager" -> Check existing bindings first, call `hl.unbind` if needed, then `o.bind` in `~/.config/hypr/bindings.lua`
- "Configure my external monitor" -> Edit `~/.config/hypr/monitors.lua`
- "Make the window gaps smaller" -> Edit `~/.config/hypr/looknfeel.lua`
- "Turn on night light" -> `cuore toggle nightlight` (for time-based schedules, edit `~/.config/hypr/hyprsunset.conf` profiles, then `cuore restart hyprsunset`)
- "Set a reminder to pickup jack in 15 minutes" -> `cuore reminder 15 "Pickup Jack"`
- "Show my reminders" -> `cuore reminder show`
- "Clear all reminders" -> `cuore reminder clear`
- "Customize the laguna theme colors" -> Overlay: put an edited `colors.toml` in `~/.config/cuore/themes/laguna/`, then re-apply the theme (see `theming.md`)
- "Run a script every time I change themes" -> Install it with `cuore hook install theme-set <script>`
- "Change how workspace labels are rendered" -> Clone `cuore.workspaces`, which switches the bar to `<username>.workspaces`, then edit the clone
- "Lock after ten minutes" -> Set `idle.lock` to `600` in `~/.config/cuore/shell.json`
- "Reset shell/bar to defaults" -> `cuore refresh shell`
- "Record my screen" -> `cuore screenrecord --fullscreen`, then `cuore screenrecord --stop-recording` (see `capture.md`)
- "Report this bug to Cuore" -> Gather diagnostics and a capture of the problem, then file it (see `contributing.md`)
