# Roadmap

Where Cuore is and what comes next. DECISIONS.md has the reasons, by number.

Every piece of work ends the same way: `make lint`, `make test` and `make security` pass
in every repository it touched, and a real install in a virtual machine (UEFI, encrypted
disk) shows the installer, the chooser, the desktop, the launcher, a theme switch and
Super + K working.

## Done

- **The desktop** (D61): an Arch Linux distribution with Hyprland, forked from an
  existing desktop and renamed throughout. Packages come from the official Arch
  repositories or from Cuore's own signed repository. Nothing talks to the network
  unless you switched it on (docs/network.md).
- **The base is the system only**: no app is installed that you did not pick.
- **The chooser** (`cuore choose`): apps, web apps, AI tools, developer tools, browsers,
  editors, terminals, games and hardware fixes, all unticked on a fresh install. The
  menus and Super + K show only what is installed.
- **The ISO**: a guided, offline install: keyboard, language and region, account,
  computer name, time zone, disk and encryption (next to Windows if you want), terminal,
  extras. Encrypted disk, btrfs with snapshots, the Limine boot menu. Never auto-login.
- **Updates**: `cuore update` takes a snapshot first; migrations carry an installed
  system forward; a snapshot can be booted from the boot menu (docs/rollback.md).
- **Accessibility and language**: high-contrast themes, font and cursor size in the
  installer, every screen usable from the keyboard, translatable text (`po/`).
- **Maintenance** (docs/maintenance.md): versions and a changelog; three channels (edge,
  rc, stable); a check of every release candidate that updates the previous version in a
  virtual machine; a monthly review of upstream's changes; a signing key with a routine
  for renewing and replacing it (docs/keys.md); a daily check that Cuore's patched
  packages have not fallen behind Arch's.
- **Hardware fixes** that apply by themselves on the hardware that has the fault, and
  optional ones under Install > Hardware.

## Before the first release

- [ ] Backgrounds worth looking at on a large screen, for every theme
- [ ] A release ISO built from the stable channel, signed, with checksums
- [ ] A last install from that ISO in a virtual machine
- [ ] A nightly install check against the current Arch repositories

## Later

- [ ] The gesture button of Logitech MX mice
- [ ] Function keys of keyboards that send unusual codes
- [ ] A calculator of Cuore's own, on the calculator key
- [ ] A Markdown writing app
- [ ] Gliding scroll in every program
- [ ] A floating workspace layout
