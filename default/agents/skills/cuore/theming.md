# Themes, Backgrounds, and Fonts

Read this before changing themes, backgrounds, fonts, or theme colors.

## Theme Commands

```bash
cuore theme list              # Show available themes
cuore theme current           # Show current theme
cuore theme set <name>        # Apply theme ("Cuore Light" and "cuore-light" both work)
cuore theme bg next           # Cycle background
cuore theme install <url>     # Install from git repo
```

## Making a New Theme

1. Create a directory under `~/.config/cuore/themes`.
2. See how an existing theme is done via `/usr/share/cuore/themes/laguna`.
3. Download a matching background (or several) from the internet and put them in `~/.config/cuore/themes/<name-of-new-theme>/backgrounds/`.
4. When done with the theme, run `cuore theme set "Name of new theme"`.

Additional user backgrounds for any theme (stock or custom) go in
`~/.config/cuore/backgrounds/<theme-slug>/`.

## What a Theme Installed From a Repo May Not Contain

A theme the user wrote by hand in `~/.config/cuore/themes` is unrestricted, as
are Cuore's own themes. From a theme cloned by `cuore theme install`, Cuore
drops only what runs code: any `*.lua` (Hyprland requires a theme's
`hyprland.lua` and `gum_env.lua` at login, Neovim loads `neovim.lua` at startup),
the terminal configs `alacritty.toml`, `foot.ini`, `ghostty.conf` and
`kitty.conf` (each names the program the terminal launches), and `vscode.json`
(names a VS Code extension to install). Those are regenerated from `colors.toml`
through `$CUORE_PATH/default/themed/*.tpl`, and named on stderr.

Everything else a cloned theme ships is kept, including `btop.theme`,
`chromium.theme`, `helix.toml`, `icons.theme`, `keyboard.rgb` and `shell.toml`.
Cuore tells a cloned theme from the user's own by the `.git` directory a clone
leaves behind.

To change how Cuore themes an app for every theme, write the template rather
than the theme: `~/.config/cuore/themed/<config-name>.tpl` overrides the
built-in one. See `docs/theming.md` in the Cuore repo.

## Customizing a Stock Theme

Never edit stock themes under `/usr/share/cuore/themes/` — changes are lost
on update. Two safe options:

Both write into `~/.config/cuore/themes`, where a theme the user wrote is
unrestricted — the list above applies only to a theme cloned from a repo.

**Overlay (preferred for small tweaks):** create a user theme directory with
the SAME slug containing only the files you want to change. When the theme is
applied, the stock theme is copied first and your files win on top:

```bash
mkdir -p ~/.config/cuore/themes/laguna
cp /usr/share/cuore/themes/laguna/colors.toml ~/.config/cuore/themes/laguna/
# Edit the copied colors.toml, then re-apply:
cuore theme set laguna
```

**Fork:** copy the whole stock theme under a new name for a fully independent
variant:

```bash
cp -r /usr/share/cuore/themes/laguna ~/.config/cuore/themes/laguna-custom
# Edit ~/.config/cuore/themes/laguna-custom/, then:
cuore theme set laguna-custom
```

## Fonts

```bash
cuore font list               # Available fonts
cuore font current            # Current font
cuore font set <name>         # Change font
```
