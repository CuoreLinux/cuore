# Updates

Cuore and your packages are kept up to date via _Update > Cuore_ in the Cuore menu (`Super + Space`).

An update first takes a snapshot of the system. Then it updates every package in one step, from Arch Linux's official mirrors and from Cuore's own signed [package repository](https://github.com/CuoreLinux/cuore-pkgs), runs any migrations (one-time changes that bring your settings in line with the new version), and updates packages from the [AUR](https://aur.archlinux.org/) if you have any. Nothing updates on its own: updates run when you start them.

Cuore doesn't check for updates in the background unless you switch that on under _Setup > Update Checks_. With it on, a circle arrow appears to the right of the clock when an update is waiting; click it to start.

### Four channels

Cuore is updated along four channels: stable, RC, edge, and dev. New installations start on the stable channel, which tracks the [official releases](https://github.com/CuoreLinux/cuore/releases). Every channel takes Arch packages from Arch's official mirrors, so the snapshot taken before each update is your way back if something breaks.

The edge channel gets Cuore's newest development builds, to spot problems early. Use it if you're comfortable recovering a system that has problems.

New releases are tested on the RC (release candidate) channel first. If you'd like to help test, say hello in [the discussions](https://github.com/CuoreLinux/cuore/discussions).

Finally, there's the dev channel, which links Cuore directly to a git checkout of the source code in `~/cuore`, combined with the edge packages. You should only use this channel if you're an experienced Linux user, working directly on Cuore, and willing to tolerate breakage.

You can switch between channels using _Update > Channel_ from the Cuore menu (or `cuore-channel-set` in the terminal).

### Firmware updates

Many laptops and devices get firmware updates (for the firmware itself, SSDs, docks) through the Linux Vendor Firmware Service. _Update > Firmware_ in the Cuore menu fetches and installs what your hardware has waiting, installing `fwupd` the first time. Some firmware can only be written during a restart, so it may ask for one.

### Warning about direct pacman/yay updates

Running `pacman -Syu` or `yay -Syu` yourself skips the snapshot and migrations that Cuore runs with new packages, so Cuore stops a direct system upgrade and points you to `cuore update`. The message also says how to go ahead anyway for one transaction.

### Rolling back bad updates

If something goes wrong after an update, you can go back to the snapshot taken before it: restart, choose the snapshot in the boot menu, and keep it. [System snapshots](47-system-snapshots.md) has the steps.

If your configuration files are damaged, `cuore reinstall` in the terminal reinstalls Cuore. This will reinstall all the default Cuore packages, put you on stable and downgrade any packages that are too new, and reset all the configuration files. Note that all your user config changes to the Cuore defaults will be overwritten doing this!

## When the system falls behind

Arch's packages change every day. If the system has not been updated for a week and packages are waiting, the update mark in the bar appears even without a new Cuore, provided _Setup > Update Checks_ is on. After a long gap, installing something new can fail with `failed retrieving file ... 404`: the local package list names files the mirrors no longer carry. Run _Update > Cuore_ first, then install. Do not refresh the package list on its own (`pacman -Sy`); that leaves a half-updated system.

