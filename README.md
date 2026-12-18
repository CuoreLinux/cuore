# Cuore

**An Arch Linux desktop where every app is your choice.**

Cuore (Italian for "heart") is a Linux distribution built on [Arch Linux](https://archlinux.org/),
the tiling window manager [Hyprland](https://hypr.land/), and
[Quickshell](https://quickshell.org/). It's a keyboard-first desktop with a bar, launcher,
menus, notifications, a lock screen, 14 themes (two of them high contrast), and
snapshots before every update that you can go back to from the boot menu
([docs/rollback.md](docs/rollback.md)).

What it doesn't have is preinstalled apps. During installation you pick a terminal, a theme
and text and pointer sizes, then see a list of apps, web apps, browsers, editors, developer
tools and AI tools, all unticked. Only what you tick is downloaded. Change your mind any time with `cuore choose`.

> Cuore is in early development and not ready for use yet. See [ROADMAP.md](ROADMAP.md).

## Where it comes from

Cuore started as a fork of [Omarchy](https://omarchy.org/) 4.0.4 (MIT). It keeps what made
that good: a styled Hyprland desktop that installs easily and works at once. It changes one
thing at the root: nothing is chosen for you. Every app is your pick.

Cuore is independent. No company is behind it, it has no accounts and no services, and an
installed system contacts nothing of upstream's. Upstream's copyright notices are in
[NOTICE](NOTICE).

## Principles

- You choose every piece. Nothing is installed for anyone else's benefit.
- No telemetry and no uploads. The only network traffic is the packages you chose and
  the updates you start.
- Open to everyone: usable from the keyboard alone, with a high-contrast theme and larger
  text and cursor options.

The full list is in [PRINCIPLES.md](PRINCIPLES.md).

## Contributing

Everyone is welcome. [CONTRIBUTING.md](CONTRIBUTING.md) says how to report a bug,
suggest an app or send a change; everyone taking part follows the
[Code of Conduct](CODE_OF_CONDUCT.md), and [GOVERNANCE.md](GOVERNANCE.md) says who
decides what.

## Development

- `make lint` checks our scripts.
- `make test-local` runs our tests.
- `make test` runs everything in an Arch container.
- `make security` scans for secrets.

The installer never runs on a developer's machine; real installs happen in a VM.
See [CONTRIBUTING.md](CONTRIBUTING.md) for how changes are made and [DECISIONS.md](DECISIONS.md)
for why things are the way they are.

## License

GPL-3.0. Parts come from other projects under the MIT licence; their notices are in
[NOTICE](NOTICE).
