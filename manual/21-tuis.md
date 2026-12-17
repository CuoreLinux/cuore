# TUIs

Terminal apps (TUIs) run inside the terminal. Fastfetch comes with Cuore; the others here are chooser extras under _Terminal tools_ or _Developer tools_, and their hotkeys work once they are installed.

## Lazygit

[Lazygit](https://github.com/jesseduffield/lazygit) is a git app, like GitHub Desktop, that runs in the terminal.

You can run it directly, by going to any directory managed by git and running `lazygit`. With LazyVim set up in Neovim, `Space G G` starts it there.

You hop between the different panes using `Tab`. In the Files pane, you select files for staging using `Space`, and then you can create a new commit using `c`. You can see all the commands available using `?`.

## Lazydocker

[Lazydocker](https://github.com/jesseduffield/lazydocker), by the same author, manages Docker containers and images in the terminal.

You can start it with `Super + Shift + D`.

You stop a container using `s` or start/restart it using `r`. See all commands using `?`.

## Btop

[Btop](https://github.com/aristocratos/btop) shows memory, CPU, disk and network use. It also lists all active processes, and allows you to manage them.

Cuore calls it Activity, and you start it by hitting `Super + Ctrl + T`. It opens as a floating window, which you can tile with `Super + T`.

## Herdr

[Herdr](https://github.com/herdrdev/herdr) is a terminal workspace manager that gives you workspaces, tabs, and panes, and keeps them all running in a persistent session you can detach from and come back to later.

You start it (or reattach to your existing session) with `Super + Ctrl + Return`. Cuore comes with a Herdr configuration that matches its Tmux one, so the prefix key is `Ctrl + Space` here too. You can browse all the keybindings with `Super + Ctrl + K`.

## Fastfetch

[Fastfetch](https://github.com/fastfetch-cli/fastfetch) shows system information, like kernel version, uptime, theme, CPU, memory, and more.

Cuore has packaged this as _About_ in the Cuore menu (`Super + Space`).

## Disk Usage

When the disk fills up, _Disk Usage_ in the app launcher (`Super + Space`) shows what takes the space: [dua](https://github.com/Byron/dua-cli) on the whole file system, biggest first, where you can open folders and delete from inside it.

## What about Wi-Fi and Bluetooth?

Wi-Fi and Bluetooth have no terminal apps: the Cuore shell handles them. Click the Wi-Fi icon in the top bar (or hit `Super + Ctrl + W`) to see networks and connect, and click the Bluetooth icon (or hit `Super + Ctrl + B`) to pair and connect devices. See [networking](35-networking.md) for the full story.

## Adding your own

Any terminal program can become an app in the launcher. Go to _Install > TUI_ in the Cuore menu (`Super + Space`), give it a name, a launch command, a window style, and an icon, and it'll show up in the app launcher like any other application. You can remove it again under _Remove > TUI_.
