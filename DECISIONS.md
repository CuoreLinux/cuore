# Decisions

The decisions that shape Cuore, in the order they were made. Each has a number that the code and the documents refer to. New ones are added at the end; an entry is never changed afterwards, only replaced by a later one.

Entries up to D215 are a shortened record of the project's first months.

D1 to D60 belong to two earlier approaches that were set aside (see D61); they are kept so the numbers stay whole.

## D1. Name and command (2026-09-25)

The project's first name and command were chosen; both were later changed. Replaced by D68.

## D2. Principles are non-negotiable (2026-09-25)

The principles (no store or central index, no preinstalled third-party apps, local-first, safe defaults) are fixed, and features that would break them are out of scope.

## D3. License: GPL-3.0 (2026-09-25)

Cuore is licensed under GPL-3.0 so that it and its derivatives stay free software.

## D4. Base: Arch Linux; minimal Arch first, ISO later (2026-09-25)

The first installer ran on top of a minimal Arch Linux install, with a bootable ISO planned for later.

## D5. CLI: one Go binary; huh and bubbletea for the TUI (2026-09-25)

The first installer was a single static Go binary with Charm's huh and bubbletea for interactive screens.

## D6. Rollback: btrfs, snapper, limine (2026-09-25)

Rollback uses a btrfs root, a snapper snapshot before every update and bootable snapshots through Limine.

## D7. Desktop order (2026-09-25)

Hyprland comes first, with niri, Sway, GNOME and KDE planned afterwards.

## D8. Capability model from day one (2026-09-25)

Each environment module declared capabilities and plugins declared what they need, so only supported features were offered.

## D9. Theme engine: base16-style palette plus templates (2026-09-25)

Themes were one base16-style palette file plus a template per app config.

## D10. Web apps and plugins as plain folders (2026-09-25)

Web apps and plugins were plain folders with a manifest in the user's data folder, easy to write by hand and to share with git.

## D11. Security baseline (2026-09-25)

The security baseline was signed and checksummed releases, recommended disk encryption and firewall, visible per-command sudo, official repositories by default with opt-in AUR, and backups with atomic writes for user files.

## D12. No CLI framework in Phase 0; standard library only (2026-09-25)

The first command-line skeleton used only Go's standard library, with no CLI framework.

## D13. Root is refused everywhere; one narrow exception planned for Phase 4 (2026-09-25)

The Go installer refused to run as root for every command, with one exception planned for a live ISO install step.

## D14. LUKS in Phase 1 via a provided archinstall config (2026-09-25)

Disk encryption was offered through a provided archinstall configuration, since an installed system cannot be encrypted afterwards.

## D15. Pinned dev tools installed per repository (2026-09-25)

Development tools were installed per repository at pinned versions so local and CI results match.

## D16. Tests never need root on the host; root refusal tested in a container (2026-09-25)

Tests never needed root on the host; the root refusal was tested inside a container.

## D17. Exit codes (2026-09-25)

Exit codes were 0 for success, 1 for an error, 2 for a usage error and 3 for a command not implemented yet.

## D18. No personal email as the security contact (2026-09-25)

SECURITY.md lists no email address, and reports go through GitHub's private vulnerability reporting.

## D19. WriteAtomic follows symlinks and keeps existing permissions (2026-09-26)

Atomic writes followed symlinks and kept a file's existing permissions, so dotfiles managed as links into a git repository were not detached.

## D20. One backup folder per run; back up on every changed overwrite (2026-09-26)

Backups made during one run went into a single timestamped folder, and every overwrite that changed a file was backed up.

## D21. Undo for config changes, offered by notification, no countdown (2026-09-26)

Every run that changed user files recorded a journal so the change could be undone, offered by notification or prompt with no countdown and no automatic revert.

## D22. SafeJoin rejects every "..", and checks symlinks at call time (2026-09-26)

The path-joining helper rejected every ".." segment, absolute paths and symlinks that resolve outside the base folder.

## D23. Edit detection warns; backups stay on every change (2026-09-26)

A record of the hash of each written file was used to warn before overwriting hand-edited files, while every changed overwrite was still backed up.

## D24. Locations follow XDG; cuore only writes under $HOME (2026-09-26)

Locations followed the XDG variables, and the tool only wrote under the user's home folder.

## D25. `cuore undo` prompts and what `--yes` means (2026-09-26)

The undo command showed its plan and required a separate yes for each file edited since, which the --yes flag never gave.

## D26. sudo: follow the system's password timeout; three allowed programs to start (2026-09-26)

Privileged commands left password caching to the system's sudo settings, were shown one at a time with a reason, and were limited to a short allowlist of programs.

## D27. First dependency: github.com/BurntSushi/toml (2026-09-26)

User-facing TOML files were read with github.com/BurntSushi/toml, the first third-party dependency.

## D28. Module format finalized; commands can't use shells (2026-09-27)

The module format was finalized, and module commands had to be argument lists that never start a shell.

## D29. Capability resolution rules (2026-09-27)

Capability resolution rules were fixed, including that full theming implies accent theming and that contradictory declarations are errors.

## D30. Module scripts never write config files (2026-09-27)

Module scripts could run user-level commands but never write config files, so every file write stayed in the undo journal.

## D31. Package installs: pacman asks; AUR builds never run sudo behind our back (2026-09-27)

Official packages were installed with pacman's own prompt, and AUR builds resolved dependencies visibly instead of letting makepkg call sudo.

## D32. Theme engine: credited palettes, readable color names, strict templates (2026-09-27)

Palettes required an author credit, templates used readable colour names, and any unknown name failed the render.

## D33. Default themes, and Cuore's own (2026-09-27)

Six themes shipped, five well-known palettes taken unchanged with credit and an original dark theme named Cuore, each held to a text contrast of 4.5:1.

## D34. How `cuore theme` behaves (2026-09-27)

The theme command rendered everything first, wrote all files and the profile as one undoable change, and reported failed reloads without treating them as errors.

## D35. The undo offer: a notification when possible, a terminal question otherwise (2026-09-27)

The undo offer appeared in exactly one place, a notification when available and a terminal question when not, to avoid a race between the two.

## D36. Phase 1 programs, and Hyprland's own pieces fixed for now (2026-09-27)

The first phase offered 19 programs across six categories from the official repositories, with Hyprland's bar, notifications, lock and idle handling bundled.

## D37. Cuore owns the main config; your settings live in a starter file (2026-09-27)

The tool owned the main config file and loaded a starter file holding the user's own settings, so theme changes never touched them.

## D38. Terminal modules, and which file each side owns (2026-09-27)

Terminal modules split files according to each program's include order so the user's settings always win.

## D39. Shell modules theme only what the terminal doesn't (2026-09-27)

Shell modules themed only what the terminal does not, which in practice meant fish's highlighting colours.

## D40. Editor modules; VS Code installed but not themed yet (2026-09-27)

Helix, Neovim and Zed received generated themes, while VS Code was installed without a theme because it only takes themes from extensions.

## D41. Browsers, launchers, and file managers: theme what can be themed safely (2026-09-27)

Launchers were themed through include files, and browsers and file managers followed the system dark or light preference, since theming them directly would need root or profile edits.

## D42. GTK and dark/light theming; reload arguments can use the palette (2026-09-27)

GTK apps were themed through libadwaita colour overrides and the dark or light preference set with gsettings.

## D43. Add charm.land/huh/v2 and charm.land/bubbletea/v2 for the chooser (2026-09-27)

The chooser and interactive screens used huh v2 on bubbletea v2. Corrected by D46.

## D44. The chooser: rules apart from screens; no forms without a terminal (2026-09-27)

The chooser's rules were kept apart from its screens, and without a terminal every choice came from flags instead of forms.

## D45. How `cuore add` and `cuore swap` change a program (2026-09-27)

Adding or swapping a program installed the new packages first, then wrote configs, then removed the old packages, leaving old config files in place.

## D46. Correction: no huh accessible mode (2026-09-28)

The statement in D43 that forms run in huh's accessible mode without a terminal was wrong; D44 describes what the code did.

## D47. Firewall: ufw, on by default, declinable (2026-09-28)

The installer offered the ufw firewall, recommended on, denying incoming and allowing outgoing connections.

## D48. The base install: archinstall config without disks; ufw and Snapper from archinstall (2026-09-28)

The shared archinstall configuration preset only what is the same on every machine and never a disk layout, encryption settings, users or custom commands.

## D49. Allow ufw through the sudo runner (2026-09-28)

ufw joined the sudo allowlist so the installer could switch the firewall on with visible steps.

## D50. `cuore install`, and telling a terminal from /dev/null (2026-09-28)

The install command reported the state of encryption, snapshots and firewall before offering choices, and terminal detection was changed to query the kernel so /dev/null is not mistaken for a terminal.

## D51. Bootable snapshots move to Phase 4; Phase 1 snapshots before updates and documents rollback (2026-09-28)

Booting snapshots from the boot menu was deferred, with a snapshot before each update and a documented manual rollback in the meantime.

## D52. Migrations: user-level, undoable, recorded, retried on failure (2026-09-28)

Migrations ran once as the user, were undoable, were recorded only after success and were retried on failure.

## D53. Releases, the bootstrap script, and /usr/local (2026-09-28)

Releases were reproducible tarballs with signed checksums, verified by a bootstrap script before installing under /usr/local.

## D54. Self-update through the new release's own bootstrap script (2026-09-28)

Self-update verified the newest release's signed checksums and ran that release's own bootstrap script, refusing equal or older versions.

## D55. Graphics drivers are detected, and NVIDIA owners choose (2026-09-28)

Graphics drivers were detected from PCI devices, and owners of supported NVIDIA cards chose between NVIDIA's driver and nouveau.

## D56. The desktop starts at login on the first console, from the login shell (2026-09-28)

The installer offered to start Hyprland from the login shell on the first console, which needs no root and keeps the console login as the gate.

## D57. Wallpapers are drawn from the theme, shown by hyprpaper (2026-09-28)

Wallpapers were drawn as SVG from the theme's palette and shown by hyprpaper, so no pictures needed licensing.

## D58. Super + K lists the keyboard shortcuts (2026-09-28)

Super + K listed the keyboard shortcuts, generated from the same data as the key bindings.

## D59. The installer ends by starting the desktop (2026-09-28)

The installer ended by starting Hyprland directly when run from a console, instead of requiring a new login.

## D60. Cuore becomes a companion to Omarchy (2026-09-29)

Cuore became a small checklist tool for Omarchy that removed unticked preinstalled extras. Replaced by D61.

## D61. Cuore becomes an Arch Linux distribution forked from Omarchy (2026-10-03)

Cuore becomes a standalone Arch Linux distribution forked from Omarchy v4.0.4 (MIT), split across three repositories (cuore, cuore-iso, cuore-pkgs), in which every app beyond the base system is a choice. Packages come only from Arch's official repositories and Cuore's own signed repository, with no dependency on upstream's servers, and upstream fixes are picked one commit at a time. Walker was replaced by D79 and automatic login by D84.

## D62. The rebrand is a script, and it never renames hostnames (2026-10-03)

The rename from upstream's name is done by a script, tools/rebrand, so the same rename can be applied to upstream patches. Hostnames and repository addresses are never renamed, because a blind rename would point at domains Cuore does not own.

## D63. Channels keep upstream's names; packages come from Arch's mirrors and our releases (2026-10-03)

The stable, rc, edge and dev channels keep upstream's layout so upstream fixes still apply. Every channel uses Arch's official mirrors, and each channel's [cuore] repository is a GitHub release of cuore-pkgs named after the channel and architecture.

## D64. Rebrand refinements: bare repository names, vendor names, and an allow list (2026-10-03)

The rebrand script also protects upstream repository names written without a URL, accepts a short allow list of third-party addresses, and treats a vendor's name as a fact about a product instead of branding.

## D65. Our own signing key, in one file; a development key until the release key exists (2026-10-03)

The fingerprint of the key that signs Cuore's packages lives in one file that the keyring update command reads, and a test fails if upstream's key appears anywhere. A development key was used until the release key existed. Replaced by D134.

## D66. Theme set: upstream's, three from the archive, and five adapted ones (2026-10-03)

Cuore shipped upstream's 22 themes plus eight more in upstream's theme format, with wallpapers drawn from each theme's colours. Most of these were removed later (D204).

## D67. Build and test layout for the fork (2026-10-03)

The companion checklist's files leave the working branch and are kept on an archive branch. Lint covers Cuore's own scripts, Cuore's tests run locally in throwaway folders, and upstream's suite runs only in an Arch container.

## D68. The project is renamed Cuore (2026-10-03)

The project is named Cuore ("heart" in Italian), with the command cuore, the packages cuore, cuore-settings and cuore-keyring, and an open-heart logo. Nothing users can see mentions upstream; NOTICE keeps the copyright and permission notices the MIT licence requires.

## D69. Cuore's logo everywhere, and upstream's marks erased (2026-10-03)

Two SVG files are the only logo sources, and a tool renders every logo image, boot splash, login logo and unlock image from them. The icon font's logo glyph is replaced by the heart, and wallpapers showing upstream's marks are removed.

## D70. Upstream's suite is compared against unmodified upstream, and renamed fingerprints follow the rename (2026-10-03)

Upstream's test suite is judged against the same suite run on unmodified upstream in the same container, so a failure counts only if it does not also fail there. Fingerprints of stock files that the rename rewrote are recomputed for the renamed text.

## D71. No upstream image is left in the repository (2026-10-03)

Every tracked image was checked and the remaining upstream images removed, including the manual's screenshots and theme previews. A test fails if any tracked binary file contains upstream's name.

## D72. No Chromium Google sign-in workaround (2026-10-03)

The command that added Google Chrome's OAuth client to Chromium is removed, because Google restricts that client for third-party builds. Google Chrome remains available as a choice for people who want sync.

## D73. Nothing from other people without a licence and a credit (2026-10-03)

Work by third parties ships only if its licence allows it and it is credited. Upstream's wallpapers without a stated licence, several themes with unclear sources, and brand logos are removed; every remaining third-party palette is credited in NOTICE.

## D74. Upstream's "Oma" apps are gone; Cuore will have its own (2026-10-03)

Upstream's own calculator, video and writing apps leave the base packages, key bindings and manual, and Zed installs without upstream's configuration package.

## D75. The base is the system; everything else is a choice (2026-10-03)

The base package list keeps only the system (Hyprland, the shell, login and boot, sound, network, Bluetooth, printing, fonts, firewall, capture tools), and 58 packages move out to become chooser entries. The kernel is Arch's linux and the font is the official JetBrains Mono Nerd Font package. The Walker part was replaced by D79.

## D76. install.sh: Cuore on a plain Arch install, the way the ISO does it (2026-10-03)

install.sh installs Cuore on a fresh Arch install made with archinstall, requiring a user and a terminal choice, and computes the boot command line from the real disks because archinstall's boot setup cannot be assumed to match Cuore's initramfs hooks. Its automatic login on encrypted disks was replaced by D84.

## D77. Install steps don't assume apps, and no port opens for an app that isn't there (2026-10-03)

System setup enables Docker's socket and opens LocalSend's or Docker's firewall rules only when those apps are installed, since opening a port for an absent app is an exposure with no benefit.

## D78. User setup makes nothing for apps the user hasn't chosen (2026-10-03)

User setup no longer sets a default browser or mail app, and creates no folders for AI tools the user has not chosen. xdg-user-dirs joins the base because user setup needs it.

## D79. The launcher is the desktop shell's own menu, not Walker (2026-10-03)

Cuore keeps the menu built into its Quickshell shell as launcher, as upstream 4.x does, and Walker with its Elephant providers leaves the base and cuore-pkgs. The built-in menu follows the themes and needs no extra packages.

## D80. Optional hardware fixes: T14s Gen 2a sleep and speakers, and the keyboard light (2026-10-03)

Three hardware fixes become optional installs shown only on matching hardware, each with a Remove entry: fast wake from sleep and a speaker EQ for the ThinkPad T14s Gen 2a, and a service that keeps the keyboard light level on keyboards that report their own key. Two of them were later applied by default on matching hardware (D194).

## D81. The speaker EQ preset is credited (2026-10-04)

The T14s Gen 2a speaker EQ is an unchanged third-party EasyEffects preset under the MIT licence, and its notice is in NOTICE and docs/assets.md.

## D82. Network audit: nothing goes online unless the user starts it or switches it on (2026-10-04)

Every command, widget and unit that can reach the network is listed in docs/network.md. The widget for the weather, the AI usage widget and the periodic update check no longer go online on their own; update checks run only after the user switches them on, and log upload was removed.

## D83. CI judges upstream's suite against its known container failures (2026-10-04)

A file lists the upstream test files that also fail on unmodified upstream in the container, and CI fails only on a failure not on that list. Actions are pinned to commit SHAs with empty default permissions.

## D84. The login screen on every boot, and the fingerprint invitation at first login (2026-10-04)

Cuore never logs in automatically: the login screen appears on every boot, encrypted disk or not, as a second check after the disk password. The fingerprint invitation also runs at first login when a reader is detected and fingerprint login is not set up.

## D85. Some of upstream's app choices are removed everywhere (2026-10-04)

As a project decision about what Cuore offers, a number of apps and services upstream offered are removed from the menus, install and remove commands, key bindings, defaults, manual, tests and icon font. Support for hardware people already own stays.

## D86. Cuore's own screensaver animation, instead of ttfx (2026-10-04)

The screensaver uses Cuore's own animation, cuore-heartbeat, written in plain bash with ANSI escapes, in place of the ttfx tool, which had moved out of the base and left the screensaver doing nothing.

## D87. Neovim's theme colours are Cuore's own (2026-10-04)

Themes without a published Neovim colour scheme get one defined in Cuore's own template from the theme's palette, in place of a plugin downloaded on first start.

## D88. AUR packages are installed from the AUR, with yay from Cuore's repository (2026-10-04)

Packages that exist only in the AUR are installed through cuore-pkg-aur-add, which sets up yay and base-devel the first time. yay is built in cuore-pkgs from a pinned tag, so the AUR helper arrives signed from Cuore's repository.

## D89. No default editor until one is chosen; Neovim is plain (2026-10-04)

Cuore no longer assumes Neovim: no default editor exists until the user picks one, and terminal callers of $EDITOR get a message explaining how to choose. Neovim is offered as Arch packages it, with no ready-made configuration.

## D90. The chooser's catalog (2026-10-04)

The catalog file lists every extra the chooser offers, all unticked, with its group, maker, source (Arch, the AUR, Cuore's repository, a web app or mise), licence type, packages and commands. A test checks every row's shape and that packages match their source.

## D91. cuore choose (2026-10-04)

cuore choose is the chooser: it reads what is installed from the system, shows a review with each extra's source and needs, and changes nothing until the user confirms. The --choose flag only adds, so a scripted call cannot remove everything else.

## D92. The chooser during installation (2026-10-04)

Extras are chosen during installation and installed before the first boot, as the user, through the same chooser code used later. For that one step a temporary passwordless sudo rule exists and is removed when the step ends; a failed extra does not fail the install.

## D93. Shortcuts and menus follow what is installed (2026-10-04)

An app's shortcuts are bound only while the app is installed, so Super + K and the menus show only what exists. The chooser reloads Hyprland after each change.

## D94. Fixes from the first VM run of the chooser (2026-10-04)

The first VM run of the chooser led to four fixes: the header names the tick key, the screen is cleared first, already-installed items show ticked during installation, and LocalSend and Herdr come from binary AUR packages to avoid long compiles during an install.

## D95. The installer's sudo permission must sort last (2026-10-04)

The temporary sudo rule for installing extras is named so it sorts last in /etc/sudoers.d, because sudo uses the last matching rule and an earlier name lost to archinstall's wheel rule.

## D96. The firewall follows LocalSend and Docker both ways (2026-10-04)

The firewall script matches the rules to what is installed in both directions, adding and deleting LocalSend's port and Docker's DNS rules. Docker installs with ufw-docker, built in cuore-pkgs from a pinned tag, so published container ports do not bypass ufw.

## D97. Fixes from the second VM run: package lists, and believing the system (2026-10-04)

install.sh refreshes the package lists before installing extras, because the multilib list was missing and every install failed. The chooser now verifies the system after each install or removal instead of trusting the command's exit code.

## D98. AI tools get Cuore's skills; a chosen browser or mail app becomes the default (2026-10-04)

When an AI tool is installed through the chooser, Cuore's skills are linked where that tool reads them, and removed with it. A chosen browser becomes the default under the same rule as the editor, and a mail app handles mail links only if nothing else does.

## D99. install.sh keeps a repository given with --repo (2026-10-04)

install.sh --repo keeps the given repository address in the installed system's pacman.conf, so a mirror or local repository used for the install is also the one the system syncs from.

## D100. Fixes from the final VM run of (b) (2026-10-04)

Cuore's launchers for optional programs name their program with TryExec and are copied only while it is installed, so none appears for an absent app. The review no longer mentions a sudo password during installation, where none is needed.

## D101. Cutline and Jotter in the chooser; the chooser looks like Cuore (2026-10-05)

Cutline and Jotter, two MIT-licensed apps, are built in cuore-pkgs from pinned release tarballs and offered in the chooser. The chooser's screens are centred and show Cuore's logo and colours.

## D102. Cuore's colours on the installer's text console (2026-10-05)

On the Linux text console, which has 16 colours, the chooser sets the console palette to Cuore's coral, cream and dark background while it runs and restores it on exit.

## D103. Fixes from a windowed VM install with many extras (2026-10-05)

The VM window opens full screen with the picture fitted, long lines of ticked names are shortened so the list stays centred, and RetroArch installs only Arch's libretro packages because the cores upstream added came from its own server or from unpinned git.

## D104. The disk password screen is not the login screen (2026-10-05)

The disk password screen shows the heart alone with the title "Disk password" and an explanation, while the login screen shows the wordmark and the user's name, so the two cannot be confused. The boot theme uses a font the base system has.

## D105. No dictation icon without Voxtype (2026-10-05)

The bar's dictation indicator draws nothing when Voxtype is not installed. Voxtype remains a chooser extra.

## D106. Plan for the ISO (2026-10-05)

The ISO builder is forked from upstream's at the commit matching v4.0.4. The plan removes upstream's deferred first-boot setup mode, adds a language and region screen, keeps installing next to Windows, and adds a "Connect to the internet" screen used only when extras are ticked.

## D107. The ISO builder is forked; T2 Macs and Tailscale are dropped (2026-10-05)

cuore-iso takes packages only from Arch's mirror and Cuore's signed repository, uses Arch's linux kernel everywhere, and runs nothing as root on the host. Support for T2 Macs is dropped because its packages come only from an unsigned community repository, and the Tailscale option of the unattended-install drive is removed.

## D108. ShellCheck runs on every script, against a baseline (2026-10-05)

make lint runs ShellCheck on every tracked shell script, upstream's included, against a baseline file of accepted findings, so only new findings fail. Accepted findings live in the baseline instead of in comments in upstream's files, which keeps upstream picks free of conflicts.

## D109. Hardware drivers only in the AUR are offered after installation (2026-10-05)

Hardware drivers that exist only in the AUR are offered after installation, unticked and only on matching hardware, because the ISO installs offline and cannot build from the AUR. They cover older NVIDIA cards, Framework 16 keyboard lighting, TUXEDO and Slimbook keyboard backlights, and the Motorcomm YT6801 Ethernet adapter. The YT6801 driver was removed by D169.

## D110. The ISO is built in rootless podman, with pacstrap's /dev bind-mounted (2026-10-05)

The ISO is built in a rootless podman container pinned by digest. Because pacstrap cannot mount a device filesystem there, the build bind-mounts the container's own /dev instead, a one-line change made inside the throwaway container.

## D111. The workspace overview is part of the desktop (2026-10-05)

A workspace overview is a built-in part of the shell, opened by a three-finger swipe up, showing each workspace's windows as a grid of cards reachable by arrow keys or pointer. Window titles are drawn as plain text so a web page's title cannot add markup.

## D112. No "prepare for another owner" install, and no factory reset (2026-10-05)

Upstream's install without a user, its first-boot owner setup and its factory reset are removed from the system and the ISO. A reinstall formats and re-encrypts the drive with a new key, which does the reset's job more thoroughly with less code running as root.

## D113. Super + Tab is a hold-and-cycle workspace switcher (2026-10-05)

Super + Tab opens the workspace overview as a hold-and-cycle switcher: Tab moves the selection and releasing Super goes to the selected workspace. The release binding uses Hyprland's transparent, non-consuming, ignore-mods and release options so it fires reliably. Its quick-press behaviour was replaced by D117.

## D114. The language and region screen sets formats only (2026-10-05)

The language and region screen sets only the format categories in locale.conf and leaves LANG as en_US.UTF-8 until translations exist. The list is every UTF-8 locale glibc supports, starting on the keyboard's region, and the same command changes it later from the Setup menu.

## D115. The first full install from the ISO (2026-10-05)

The first complete ISO install needed three fixes: an archinstall 4.5 call that no longer accepts an offline argument, leftover calls from a removed Neovim step, and the region search, which now matches from the start of words and keeps its order.

## D116. The overview's highlight, and a "Current" tag (2026-10-05)

In the overview the current workspace carries a "Current" tag, the highlighted card has a thicker accent border, and pointer hover highlights a card only while the pointer is over it.

## D117. Super + Tab flips to the previous workspace, and the overview is in order of visit (2026-10-06)

A quick Super + Tab flips to the previously used workspace, and the overview lists workspaces in order of most recent visit. A visit counts once focus has stayed 200 ms.

## D118. The installer's terminal screen (2026-10-06)

The ISO's configurator lists Alacritty, foot, Ghostty and Kitty with none preselected, and the offline mirror carries all four so the install stays offline. A test keeps the list equal to the catalog's terminals.

## D119. The terminal screen checked in a full ISO install (2026-10-06)

The terminal screen was verified in a full offline ISO install, after which the chosen terminal was the only one installed.

## D120. The extras chooser in the installer, and getting online for it (2026-10-06)

The ISO's configurator shows the chooser for the new system, and with nothing ticked nothing touches the network. If extras are ticked and the mirror is unreachable, a "Connect to the internet" screen lists Wi-Fi networks through iwd; a failed extra never stops the install. Corrected by D122.

## D121. Sprawl is the chooser's only game (2026-10-06)

Sprawl, an MIT-licensed city-building game, is built in Cuore's repository from a pinned release tarball and is the only game in the chooser. Steam and RetroArch stay under Install > Gaming in the menu.

## D122. The extras step checked in full ISO installs, and a correction to D120 (2026-10-06)

Full ISO installs verified the extras step and produced three fixes, including a correction to D120: pacman refuses every transaction while one repository's list is missing, so the extras step sets aside any repository whose list did not sync, for that step only.

## D123. The chooser updates the system first when its package lists are missing or old (2026-10-06)

When the chooser's plan installs packages and any repository's package list is missing or older than a day, it runs a full cuore update with a snapshot first, because Arch does not support partial upgrades.

## D124. Sprawl 0.3.0 (2026-10-06)

Cuore's repository builds Sprawl 0.3.0 from its pinned release tarball; only the version and checksum changed.

## D125. The installer updates the whole system before installing extras (2026-10-06)

The ISO's extras step runs a full system upgrade after syncing package lists and before installing extras, since the offline mirror is as old as the ISO and installing from fresh lists alone would be a partial upgrade. If the upgrade fails, no extra is installed and the install still finishes.

## D126. Nothing Cuore's repository ships names Omarchy (2026-10-06)

Nothing in Cuore's repository may name Omarchy. Small patches in the PKGBUILDs of Sprawl, Cutline and Jotter reword such lines and drop Omarchy theme fallbacks, and bin/check-names fails any built package whose contents, file names or metadata contain the name.

## D127. Satty is the screenshot editor (2026-10-06)

Satty from Arch's extra repository replaces Tensaku as the screenshot editor, because Tensaku's binary is wired into upstream's project in many places and patching a Rust program each release was too costly. A migration swaps the two on existing systems.

## D128. The guided install in its final order, with a summary, in Cuore's colours (2026-10-06)

The guided install covers keyboard, language and region, account, computer name, time zone, disk and encryption, terminal and extras, with Esc going back one screen. Encryption is a visible, recommended choice, and a summary lists every answer and defaults to "Change something", so nothing is written to a disk before the user confirms. The installer uses Cuore's console colours, and the ISO never sets up automatic login.

## D129. install.sh updates the whole system before installing (2026-10-06)

install.sh refreshes archlinux-keyring, then runs a full upgrade before installing Cuore's packages, and runs a full sync and upgrade before the extras, because Arch does not support partial upgrades.

## D130. A repeatable VM install from a cidata drive: make vm-test (2026-10-06)

make vm-test installs the newest ISO unattended in a headless VM from a drive labelled CIDATA that carries the installer's answers, then boots a copy of the installed disk and checks it over SSH. The checks cover the chosen formats and terminal, LUKS under btrfs, Snapper, Limine and the login screen.

## D131. The windowed VM keeps its disk out of /tmp (2026-10-06)

The tool that boots an ISO in a window keeps its disk and firmware variables in the repository's ignored test-runs folder instead of /tmp, which is often RAM-backed, and gives the VM 6 GB and 4 CPUs.

## D132. Milestone (c) is done: the ISO installed through every screen (2026-10-06)

The ISO was installed in a VM through every screen with an encrypted disk and two extras, and the disk password screen, login screen, shell, launcher, Super + K and a theme switch all worked.

## D133. Cuore's release signing key, and CI for cuore-pkgs (2026-10-06)

Cuore's packages are signed with a key in two parts: an offline main key that only certifies, and a signing subkey that CI signs with, so a leaked subkey can be revoked without systems needing to trust a new key. In cuore-pkgs every downloaded source is pinned and a CI workflow builds every package in a clean Arch container. The key was replaced by D192.

## D134. The release key replaces the development key in what ships (2026-10-06)

Everything that ships trusts only the release main key; the development key is used only for local test builds that are never published. A Release workflow builds and signs every package, checks every signature, and publishes each channel's repository as a GitHub release, uploading new files before removing old ones.

## D135. Cuore's signed repository, checked end to end (2026-10-07)

The first Release run built and signed every package, and an ISO built from that download installed and passed every check, including that pacman on the installed system trusts the release key and uses Cuore's repository only with signatures. The offline mirror's packages are verified when the ISO is built.

## D136. cuore update trusts the shipped key and asks no keyserver (2026-10-07)

cuore update adds the public key that ships with Cuore when the signing key is not yet trusted, instead of downloading it from a keyserver. A new key reaches systems only through the cuore-keyring package or a Cuore update.

## D137. Upstream's pre-fork migrations are removed; Cuore's start at the fork (2026-10-07)

The 93 migrations inherited from upstream are removed, since no Cuore system predates the fork and some would now do the wrong thing; the migration mechanism stays. The ISO test checks that a fresh install has no pending migration and that every shipped migration runs without changing packages.

## D138. The upstream routine, proved with a real fix: the speaker tuning's realtime priority (2026-10-07)

The upstream pick routine was proved with a real fix: the speaker tuning host requests realtime priority from RTKit directly, with a migration for installed copies. UPSTREAM gains a reviewed= field naming the last upstream commit fully reviewed.

## D139. The migration check passes on a fresh ISO install (2026-10-07)

A fresh ISO install passed the migration checks: no migration pending, and every migration runs without changing a package.

## D140. Update across a migration and roll back, in the VM; milestone (d) is done (2026-10-07)

In a VM, cuore update took a snapshot and upgraded across a migration; the boot menu's Snapshots entry then booted the snapshot, and cuore-snapshot restore returned the system to it. The home folder is its own subvolume and is not part of the snapshot.

## D141. The secret scan reads Cuore's history, not upstream's (2026-10-07)

The secret scan reads the history of Cuore's own branches instead of every ref, because fetching upstream's remote brought in findings in upstream's files; the working tree is still scanned in full.

## D142. Community files, with conduct reports through GitHub (2026-10-09)

The Code of Conduct is the Contributor Covenant 2.1, with conduct reports going through GitHub's report feature and no email. CONTRIBUTING.md, GOVERNANCE.md, a pull request template and a rewritten bug form are added, and a test checks their links and commands.

## D143. Two high-contrast themes, dark and light (2026-10-09)

Two high-contrast themes ship, white on black and black on white, with every text colour at least 7:1 against the background (WCAG AAA). They also set full-strength borders, accent outlines for focus and selection, opaque windows and a plain background.

## D144. The high-contrast menu outlines the selected row (2026-10-09)

The menu template gains a selected-row border width setting so the high-contrast themes' outline of the selected row is actually drawn; the default stays 0.

## D145. Four new Cuore themes: Cuore Light, Terracotta, Laguna, Notte (2026-10-09)

Four themes of Cuore's own are added: Cuore Light, Terracotta, Laguna and Notte, built from base16 palettes with every foreground at least 4.5:1 against the background.

## D146. A pointer size, in the display panel and on the command line (2026-10-09)

The display panel gains a Pointer size row (24, 32 or 48 pixels), and cuore-display-cursor-size stores the choice, applies it to Hyprland and GTK at once, and restores it at login.

## D147. Theme, text size and pointer size at install; Cuore is the default theme (2026-10-09)

The ISO gains a Theme screen and a Text and pointer size screen using the display panel's own values, and install.sh takes matching flags. Cuore is the theme of a fresh install when nothing is picked.

## D148. The ISO asks for the theme and sizes; its test image no longer copies VM disks (2026-10-09)

The ISO's configurator writes the theme and size answers into its answers file, validates them, and saves them for user setup. The test container image now leaves out VM disk folders, which had filled the disk on each test run.

## D149. The shell's palette, qualified for Qt 6.12 (upstream b83d3df0) (2026-10-10)

Qt 6.12 adds a Color type to QtQuick that shadows the shell's Color singleton, which left a fresh install with no bar or wallpaper. Upstream's fix b83d3df0 is applied across Cuore's tree as its mechanical rule (qualify the name as Commons.Color), and a test keeps bare Color out of every QML file.

## D150. Text and pointer size at install, seen working on a fresh install (2026-10-10)

A fresh install with a high-contrast theme, the largest text and a larger pointer passed every check and showed those settings at first login.

## D151. A notice after booting a snapshot (2026-10-10)

After a snapshot is booted from the boot menu, login shows a notice naming the snapshot; clicking it opens a terminal running cuore-snapshot restore, which confirms before changing anything. The notice shipped by limine-snapper-sync is hidden because it starts before notifications are available.

## D152. Keyboard-only: every installer, chooser and menu screen, and four fixes (2026-10-10)

A full install and first login were driven with the keyboard alone, and four faults were fixed: the display panel's cursor starts on its first row, the high-contrast themes show a visible selection in grids, the chooser's group header explains Enter and Esc, and installer screens state that Esc goes back.

## D153. The installer and the chooser can be translated (2026-10-10)

Every message of the chooser, the shared setup form and the ISO installer goes through gettext, English first, with templates kept current by tools/po-update. Bash's own $"..." translation syntax is not used, because it expands a translation like code.

## D154. The first name is gone from every working branch (2026-10-10)

The project's first name is removed from every working branch and from the text of earlier entries here, an exception to the rule that entries are never edited; their decisions are unchanged.

## D155. The translatable installer, installed in the VM (2026-10-10)

An ISO built with the translatable installer was installed by keyboard in a VM, and every screen and choice worked as before.

## D156. The old branches say Cuore too (2026-10-10)

Branches nothing needed are deleted, and the kept older branches each gain one commit replacing the first name, so no branch contains it.

## D157. A maintenance milestone before the release (2026-10-10)

A maintenance milestone is added before the first release, covering how Cuore is versioned, updated and kept working. The first version is 0.1.0, a scheduled check runs against current Arch, and security reports go through GitHub's private vulnerability reporting.

## D158. The manual rewritten against what Cuore ships (2026-10-10)

Every page of the manual, the README and the update documentation was checked against the code and corrected. Two leftover assumptions were fixed in code: the screen recording notice works without mpv, and the Windows VM command adds Docker through the chooser when it is missing.

## D159. Liberation fonts in the base, and (e) seen through the installer's screens (2026-10-10)

ttf-liberation joins the base packages, because the font settings assign sans-serif and serif to Liberation families that upstream only received through an app's dependencies. A test checks that every family the font settings name comes with a base package.

## D160. Versions, tags and channels (2026-10-10)

bin/pkgver in cuore-pkgs turns a commit into a package version: a release tag gives X.Y.Z, an -rcN tag gives X.Y.ZrcN, and any remaining commit gives X.Y.ZdevN. Edge is built on every push, rc is built from a release tag, and stable is never built: the rc files are verified and promoted unchanged.

## D161. Checks that keep Cuore working after the release (2026-10-10)

A scheduled workflow in cuore-iso builds an ISO from current Arch and Cuore's edge packages, installs it in a VM, logs in and fails on shell errors, opening an issue when it breaks. A monthly workflow lists upstream's commits since the last reviewed one.

## D162. The update path in the VM, the maintenance routine, and the key's renewal (2026-10-10)

A VM scenario updates an installed system to a newer repository and checks the version, the snapshot, pending migrations and a login after restart. docs/maintenance.md and docs/keys.md describe the routine, key renewal and what to do if a key leaks, and a monthly workflow warns three months before the signing key expires.

## D163. cuore update works over SSH (2026-10-10)

cuore-update sets CUORE_PATH itself when it is unset, so an update started as an SSH command, which reads no profile, works.

## D164. The Arch check and the update path, seen working in the VM (2026-10-10)

The Arch check and the update path were both run in a VM as CI runs them and passed. The update scenario now starts the update in a login shell.

## D165. The signing key's fingerprint is published in SECURITY.md and the manual (2026-10-10)

SECURITY.md and the manual show the signing key's fingerprint and expiry, where the public key is, how to check an ISO, and which versions receive security fixes.

## D166. The first-login update notice only when updates are waiting (2026-10-11)

The first-login update notice appears only when update checks are switched on and updates are actually waiting; with checks off, the default, there is no notice and no network request.

## D167. The dry run: rc1 to stable, installed, updated to rc2 (2026-10-11)

The whole release path was rehearsed: a release candidate was built to rc, verified and promoted unchanged to stable, an ISO from stable installed and passed every check, and that install then updated to a second candidate.

## D168. Upstream: hardware and security fixes only, and it fades (2026-10-12)

From upstream, Cuore takes only hardware and security fixes that apply to code it still has, never features, apps, design or behaviour changes. The relation is one-way, and the reviews stop when they keep finding nothing worth taking.

## D169. The YT6801 adapter uses the kernel's driver; first upstream picks under D168 (2026-10-12)

The first review under D168 picked two upstream fixes: command operands are passed after "--", and NVIDIA-only video settings apply only when NVIDIA drives the display. The Motorcomm YT6801 adapter is driven by the kernel's own driver since Linux 7.2, so the AUR driver option from D109 is removed.

## D170. The Display panel's on/off toggle works (2026-10-12)

The Display panel's switch for turning a display on or off now uses hyprctl eval with hl.monitor, because the keyword form is rejected under the Lua config while still exiting 0. The output name is escaped for the Lua string.

## D171. Passwordless sudo fails closed (2026-10-12)

A temporary passwordless sudo grant is written with its own NOTAFTER deadline and removed by a wall-clock timer, so it ends on time even across sleep or if the file outlives its timer. The rule is validated with visudo before it is installed.

## D172. The user's update hook and mise run after sudo forgets the password (2026-10-12)

In cuore update, everything that needs sudo runs first, then sudo -k, then the user's post-update hook and mise tools, so user code cannot silently reuse a cached password to reach root.

## D173. Upstream reviewed up to 4c1b4cb3a944 (2026-10-12)

Upstream's backlog since v4.0.4 has been reviewed once under D168, and the reviewed= marker in UPSTREAM moves forward so the next monthly list shows only newer commits.

## D174. D170 and D171 seen working in the VM (2026-10-12)

The display toggle (D170) and the fail-closed passwordless sudo (D171) were verified on a fresh install in a VM.

## D175. The new update order, seen working (2026-10-12)

The update order from D172 was verified in a VM: the update finished, the snapshot came first, and the shell started cleanly after a restart.

## D176. Workflows name their own repository for gh; distro is the default branch (2026-10-12)

distro is the default branch of the cuore repository so scheduled workflows run. Every workflow sets GH_REPO to its own repository, because an upstream git remote can make gh act on upstream's repository by default; a test enforces it.

## D177. The login screen keeps Cuore's own look (2026-10-12)

The login screen (SDDM) keeps Cuore's own look and does not follow the user's theme or pointer size, because it runs before any user is logged in.

## D178. The ISO is hosted on Cloudflare R2 (2026-10-13)

The ISO is about 4 GB, over GitHub's 2 GiB limit per release file, so it is downloaded from a Cloudflare R2 bucket, which has no ads or tracking. The signature and checksum are also published on GitHub so a download can be checked against a second place.

## D179. CI and the secret scan run on pushes to distro (2026-10-13)

CI and the secret scan run on pushes to distro, the default branch, where work is pushed; a test fails a workflow that runs on pushes without naming it.

## D180. Natural scrolling and the workspace swipe are switches, off by default (2026-10-13)

Natural scrolling and the three-finger workspace swipe are Hyprland toggles in the Trigger > Toggle menu, off by default, stored in Cuore's state folder so the user's own input file is never edited. The scrolling default was replaced by D185.

## D181. The background is loaded by path and version (2026-11-11)

The shell's background image is loaded by path plus a version that increases on every change, because every theme's first background has the same path and a screen added later could draw the cached old picture.

## D182. The Wi-Fi network picked in the installer is kept (2026-11-11)

The installer writes each Wi-Fi network the live system joined during the install as a NetworkManager connection in the installed system, readable by root only. Nothing is written for a cable install, and 802.1X networks are not carried over.

## D183. Upstream reviewed up to 3af221e36108, with rtkit in the base (2026-11-11)

The second upstream review picked or adapted fixes for the initramfs keyboard layout, webcam detection, keyring refresh before updates, SSH setup, hibernation on unencrypted disks and Intel GPU detection. rtkit joins the base packages, because PipeWire requests realtime priority from it and Arch's pipewire package does not depend on it.

## D184. An unattended update asks nothing after a kernel update (2026-11-11)

An unattended update (-y, or without a terminal) no longer waits on the restart question after a kernel update; it reports that a restart is needed and continues.

## D185. The touchpad scrolls naturally by default (2026-11-19)

The touchpad scrolls naturally by default, as most touchpads do, while the scroll wheel and TrackPoint are unchanged. The toggle stays, and a migration removes the old switch file from installed systems.

## D186. Quick Settings: the everyday switches in one bar panel (2026-11-19)

A Quick Settings bar panel gathers eight everyday switches: Night Light, Do Not Disturb, Stay Awake, Window Gaps, and on suitable hardware Touchpad, Natural Scrolling, Workspace Swipe and Battery Percentage. It reuses the existing toggle commands, so nothing is stored twice. Its change to the bar indicators was replaced by D187.

## D187. The three Quick Settings modes keep their mark in the bar (2026-11-19)

Night Light, Do Not Disturb and Stay Awake are bar indicators again, but active-only: the glyph shows while the mode is on and a click switches it off.

## D188. A second lock in one session locks again, and the speaker EQ starts with the desktop (2026-11-19)

Lock requests read the lock state directly, adapted from upstream d1a614ce6, because a stale binding made every lock after the first one do nothing and a computer could suspend unlocked. The speaker EQ service starts only once the graphical environment is up, since EasyEffects needs a display.

## D189. Security review of November 2026: upstream fixes re-read, and Cuore's own code audited (2026-11-19)

A security review re-read upstream's security-related commits and audited the installer, privileged commands and package pipeline. Twelve upstream fixes were picked and two adapted; NetworkManager's connectivity check is switched off, and the first boot removes the installer's temporary sudo grant if an interrupted install left it.

## D190. The audit's findings in the installer and the package pipeline (2026-11-19)

Package building and signing run in two containers, so build code never shares a keyring with the signing subkey; the signing container has no network and no build tools. Installer fixes: a cancelled install removes its temporary sudo rule, Esc out of a disk change restores the earlier answers, a free-space install removes only stale Limine entries, and the summary no longer shows the password's length.

## D191. A locked keyring without disk encryption, and the audit's small items (2026-11-19)

On an unencrypted disk the install creates a keyring encrypted with the account password instead of a passwordless one; on an encrypted disk nothing changes. The update log moves out of /tmp into the user's state folder, and Rust and OCaml install from Arch's rustup and opam packages.

## D192. A new release key (2026-11-19)

Packages are signed with an offline main key and a signing subkey. The main key was replaced in November 2026 and the old one revoked through the cuore-keyring package, because the earlier signing subkey had been readable by package build code (D190). Systems installed before the change need the new key or a reinstall (docs/keys.md).

## D193. The keyboard light comes back after sleep (2026-11-20)

With the keyboard light option installed, the chosen level is kept in a runtime file that the brightness command reads, so the light returns to it after sleep even when no screen blank came first. A migration restarts the running sync service.

## D194. The menu card fits a parent it wasn't opened on; two hardware fixes apply by themselves (2026-11-20)

Going back from a submenu to a parent menu that was never shown lets the menu card grow to the parent's height. The fast-wake fix for the ThinkPad T14s Gen 2a and the keyboard light fix apply by themselves on matching hardware, since they mend a fault and change nothing else; the speaker EQ stays a choice. The card's placement was corrected by D196.

## D195. The second half of the security review (2026-11-20)

The second half of the security review read the disk encryption setup (LUKS2, aes-xts-plain64, argon2id, no keyfile), the ISO build, the remaining root commands and package publishing, and found no critical or high fault. The release ISO is built from published stable packages, bin/publish verifies every signature and refuses development builds for rc or stable, and build-machine bytecode is removed from the ISO.

## D196. The grown menu card is centred (2026-11-20)

When the menu card grows for a taller parent menu, its top moves to where that menu sits when opened first, so the card is centred.

## D197. Shortcuts to menu actions summon them (2026-11-20)

Shortcuts whose route is a menu action (theme, background, reminder) use cuore-menu summon, which closes an open menu and runs the action, where a toggle would only have closed the menu.

## D198. Three more VM installs; tips that name extras say so; the keyring holds the key it revokes (2026-11-25)

Three more VM installs passed: a BIOS install, an install beside a second disk holding a different system, and an update across six weeks of Arch packages. Install tips that name apps now call them extras, and cuore-keyring carries the public half of the revoked key so pacman-key can disable it without an error.

## D199. Upstream looked at again in December: a dark screen after sleep fixed, six fixes picked (2026-12-07)

A lock that blanked the panel before sleep left it dark after resume; adapted from upstream, a lid-open step and the lock service's sleep detection now light a locked screen on wake. Six smaller upstream fixes were picked, and upstream's new boot path, Secure Boot signing and TPM unlock were not taken.

## D200. Fingerprint setup installs Arch's libfprint (2026-12-08)

Fingerprint setup installs Arch's libfprint and fprintd in place of a git package that only upstream's package server carried, which had stopped the setup on every computer. A reader that only the git version supports will not enrol until Arch's package catches up.

## D201. Bugs, features and open questions are GitHub issues (2026-12-08)

Bugs, features and open questions are tracked as GitHub issues in the repository they belong to, and commits name the issue they work on. Security reports still follow SECURITY.md.

## D202. Every package name is checked against the repositories; Hermes Desktop goes (2026-12-14)

tools/package-names lists every package name Cuore hands to pacman or the AUR helper and checks each against Arch's repositories, Cuore's repository and the AUR, and a test fails on any name not yet looked up. The first run removed the Hermes app choice, whose package no repository carries, and moved supergfxctl to the AUR helper.

## D203. Notifications and due reminders make a sound (2026-12-14)

Notifications of normal or critical urgency and due reminders play a sound through pw-play from Arch's standard sound theme package, which joins the base. Do Not Disturb silences them, low urgency stays silent, and a toggle turns sounds off.

## D204. Cuore ships only its own themes (2026-12-14)

Cuore ships only its own themes; the 25 themes named after upstream or public colour schemes are removed, leaving eight. A migration moves a system on a removed theme to Cuore, and a user's own theme of the same name is left alone.

## D205. `cuore theme make` builds a theme from a color or a picture (2026-12-14)

cuore theme make builds a complete theme in the user's config folder from a colour or a picture, moving every text colour until it reaches 4.5:1 against the background. It is written in Python with the standard library and draws with ImageMagick; librsvg joins the base packages by name. Its single drawn background was replaced by D206.

## D206. Four drawn backgrounds for every drawn theme (2026-12-14)

cuore theme make draws four background designs (heart, dunes, beams, bloom), and each drawn theme ships all four at 3840x2160 as JPEG. The high-contrast themes keep plain backgrounds.

## D207. Six new themes: Battito, Battito Light, Bosco, Glicine, Limone, Sabbia (2026-12-14)

Six themes made with cuore theme make are added (Battito, Battito Light, Bosco, Glicine, Limone, Sabbia), for fourteen shipped themes. The program now names only icon theme variants that yaru-icon-theme ships.

## D208. Screens are arranged on a map, and a new screen gets a scale from its size (2026-12-15)

An Arrange Screens panel shows connected screens as tiles that are dragged into place and snap edge to edge, and the arrangement is written to monitors.lua. A screen seen for the first time gets a scale from its resolution and physical size, about 110 pixels per inch at scale 1.

## D209. The close key asks first for apps the user ticks (2026-12-15)

Super + W runs cuore-hyprland-window-close, which shows a Close or Cancel prompt for apps the user ticks under Setup > Ask Before Closing and closes every remaining window at once. The list is plain data compared with a window's class and never run.

## D210. Drawn backgrounds are smoothed and grained before they are saved (2026-12-16)

cuore theme make smooths each drawing at 16 bits per channel, adds fine grain and saves at JPEG quality 94, because 8-bit gradients showed visible bands on large displays. The shipped backgrounds are redrawn that way.

## D211. Screen arrangements are remembered per set of screens (2026-12-16)

The scale and place of every screen are remembered per set of connected screens, with a screen identified by the make, model and serial the compositor reports, and are reapplied when that set returns. Connector names alone are not stable between connections, and a built-in panel needs different places with different external screens.

## D212. Cuore builds sddm itself, with one upstream fix (2026-12-16)

Cuore installs cuore-sddm, Arch's sddm 0.21.0 PKGBUILD plus upstream commit da0b64d, which stops the greeter quitting at login and so avoids a race that can stall and then kill a new login. A separate package name is needed because Cuore's repository comes after Arch's in pacman.conf. Corrected by D213.

## D213. A migration moves installed systems to Cuore's sddm (2026-12-16)

A migration installs cuore-sddm on systems that have Arch's sddm and restores the shared PAM and script files as they were, because pacman does not replace a package across repositories that precede Cuore's and would set edited files aside.

## D214. A daily check says when Arch moves past a package Cuore patches (2026-12-16)

cuore-pkgs runs a daily check that compares each PKGBUILD marked as Cuore's build of an Arch package with the version Arch ships, and opens an issue when they differ, so a patched package does not silently fall behind.

## D215. The screen setup is saved before monitors.lua is written (2026-12-17)

The screen scale and arrange commands save the remembered setup before they write monitors.lua, because writing that file triggers a reload that reapplies the saved setup. When a scale change makes a screen larger its neighbours move first; when smaller, it is scaled first.

## D216. The repositories are prepared for publication (2026-12-17)

Before publication the repositories were cleared of private working notes: this file became a shortened record that keeps every number, and comments and documents no longer describe one person's computer or point at earlier issue numbers. The release key keeps its fingerprint and carries the project's address as its only identity. The key retired in D192 was never trusted by a published system, so the keyring package no longer ships it; `cuore-revoked` and `revoked.gpg` stay, empty, for the day a key has to be revoked. `tools/private-terms`, run by `make security`, fails when a tracked file holds a term from a list kept outside the repository.

## D217. Cuore says where it comes from (2026-12-18)

README.md, PRINCIPLES.md and the website name Omarchy as the project Cuore was forked from, and say what Cuore changes: every app is the user's choice, and the project is independent. This replaces the earlier rule that nothing a user can see names upstream (D68): a fork that does not say so looks as if it were hiding it. The installed system is unchanged: nothing that is packaged names upstream, and nothing contacts upstream's servers.
