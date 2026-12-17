# Making your own theme

## The short way

**Style > Make Theme** in the menu asks for a name, a color or a picture, dark or light, and shows the four background drawings in your colors to pick from. The same from a terminal is `cuore theme make` with no arguments.

Or say it all at once:

    cuore theme make ember --color '#e5677a'            # a dark theme around one color
    cuore theme make paper --color '#2f6fb0' --light    # a light one
    cuore theme make harbour --image ~/Pictures/harbour.jpg --apply

From a color, the palette is built around it and four backgrounds are drawn in it: `heart`, `dunes`, `beams` and `bloom`. `--style dunes` puts that one first; switch between them with the background picker (Super + Ctrl + Space). From a picture, the colors are taken from the picture and the picture becomes the background. Every color used for text is checked to be readable on the theme's background. The theme lands in `~/.config/cuore/themes/[name]`, where you can edit `colors.toml` by hand afterwards; `--force` makes it again.

The rest of this page is the long way: every file a theme can hold.

You can add your own themes to `~/.config/cuore/themes`. Copy one of the existing ones as a start (they're in `/usr/share/cuore/themes`) and change it. As long as your theme is inside that folder, it'll be included in the theme selection menu.

The main file you have to tweak is `colors.toml`. That defines the color set that's then used to generate configurations for the terminal (Foot/Alacritty/Ghostty/Kitty), btop, Chromium, Hyprland, Neovim, Helix, Cursor, Obsidian, and the entire Cuore shell (top bar, menu, notifications, OSD, and lock screen).

### What an installed theme can contain

A theme you write yourself in `~/.config/cuore/themes` can contain whatever you like — it's your machine and your file, and Cuore applies all of it.

A theme you install from someone else's repo with `cuore theme install` keeps everything that's colour, and loses the handful of files that would run code on your machine: any `.lua` file, the terminal configs (`alacritty.toml`, `foot.ini`, `ghostty.conf`, `kitty.conf`), and `vscode.json`. A theme's `hyprland.lua` is Lua your compositor runs at login, a terminal config names the program your terminal starts, and `vscode.json` names a VSCode extension to install. Installing someone's theme should change what your desktop looks like, never what it runs.

Everything else still works exactly as the theme author wrote it — `btop.theme`, `chromium.theme`, `helix.toml`, `icons.theme`, `shell.toml`, the backgrounds and the previews are all kept. Only what was dropped gets regenerated from `colors.toml` on your machine.

Cuore tells the two apart by whether the theme has its own git repo inside it, which is what `cuore theme install` leaves behind when it clones. So a theme you wrote stays yours, and one you pulled off the internet stays colours.

### Light mode

If you're making a light mode theme, set `mode = "light"` at the top of your `colors.toml`. Then it'll automatically be paired with light mode for all the apps. (The old way of dropping an empty file called `light.mode` in the root of your theme still works too.)

### Icon colors

If you'd like to color-match the file manager icons to your theme, add a file called `icons.theme` with the name of the icon set you want to use. By default, the options are: `Yaru Yaru-blue Yaru-dark Yaru-magenta Yaru-olive Yaru-prussiangreen Yaru-purple Yaru-red Yaru-sage Yaru-wartybrown Yaru-yellow`.

### Unlock image

Themes supplied with `unlock.png` and `preview-unlock.png` images will be listed under _Style > Unlock_. Your `unlock.png` should preferably be a transparent png. And you can create the preview image using `cuore plymouth preview`.

### Theming apps Cuore doesn't cover

If you use an app that isn't in that list, you can teach Cuore to theme it yourself with a template. Drop a file in `~/.config/cuore/themed/` named after the config it generates plus a `.tpl` extension, and write the config with `{{ background }}`, `{{ foreground }}`, `{{ accent }}`, `{{ red }}`, `{{ color0 }}` through `{{ color15 }}`, and the rest of the palette as placeholders. Every time you switch themes, the file is regenerated with that theme's colors.

There's a fully commented `alacritty.toml.tpl.sample` in that folder to copy from — it lists every variable you can use, plus the `_strip` and `_rgb` modifiers for apps that want their colors without the `#` or as decimal RGB. Your templates take priority over Cuore's own, so you can also use this to override how a built-in app gets themed.

### Distributing your theme

If you want to distribute your theme so others can use it, you need to put it on a public git server, like GitHub. Then people can install it using _Install > Style > Theme_ in the Cuore menu using that URL. Name the repository `cuore-[themename]-theme`, and the theme shows as `[themename]` in the theme menu after installation.

That leftover `[themename]` becomes the theme's directory name, so it has to be one Cuore can hand around safely: it must start with a letter, a digit, or an underscore, and the rest may hold letters, digits, `.`, `_`, `+`, and `-`. Capitals are lowercased for you, but anything else — a space, a quote, a non-English character — is refused at install time rather than turned into a directory name. So `cuore-tokyo-night-theme`, `cuore-flexoki_light-theme`, and `cuore-c++-theme` all install fine.

Remember that once it's installed from a repo, any `.lua`, terminal config or `vscode.json` it ships is dropped, so don't build the theme around those.

Share your theme by publishing its git repository; anyone can install it with `cuore theme install <url>`.
