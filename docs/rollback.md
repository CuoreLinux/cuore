# Undoing an update

Before every `cuore update`, Cuore takes a snapshot of the system with Snapper
(PRINCIPLES 5). If an update leaves your computer in a state you don't want, you can
go back to how it was just before.

## What a snapshot holds

A snapshot holds the system: programs, settings in `/etc`, and everything else
outside your home folder. Your home folder (`/home`) is kept apart, so going back
never undoes your own files or the changes an update made to your settings there.

Snapper keeps the last five update snapshots. Each one is named after the Cuore
version it was taken from, for example `0.1.0dev167-1`. List them with:

```sh
sudo snapper list
```

## Going back

1. Restart the computer. The boot menu shows for a few seconds; press an arrow key
   to stop the countdown.
2. Choose **Snapshots** and press Enter, then choose the snapshot from before the
   update (the date and time are shown) and its `linux` entry, and press Enter.
3. Unlock the disk and log in as usual. The system now looks as it did before the
   update, but it is running from a temporary copy: anything you change is lost at
   the next restart.
4. A notice says which snapshot is running. To make it permanent, click the
   notice, or open a terminal and run:

   ```sh
   cuore-snapshot restore
   ```

   Either way it asks for your password, then shows the snapshot and asks before
   doing anything: press `r` to restore, then give a short description for the
   backup it keeps of the system you are leaving (for example `before rollback`). When it says "Restore complete", answer `y` to
   restart.
5. After the restart Cuore runs the restored system. The system you left is kept as
   a snapshot with the description you gave, so you can go back to it the same way.

If you only wanted to look, restart without running `cuore-snapshot restore` and
the computer starts the current system again.

## When the next update comes

After going back, `cuore update` offers the same update again. If it was a problem
in Cuore, wait for a fixed version before updating. Changes an update made in your
home folder stay, and the update's migrations, which are recorded in your home
folder (`~/.local/state/cuore/migrations`), don't run a second time.

## How it works

`limine-snapper-sync` adds every Snapper snapshot to the Limine boot menu. A snapshot
is read-only, so the initramfs boots it with a writable layer in memory on top (the
`btrfs-overlayfs` hook). `cuore-snapshot restore` runs `limine-snapper-restore`
with the `replace` method (`/etc/limine-snapper-sync.conf`): it moves the current
system subvolume aside as a new snapshot and puts a writable copy of the chosen
snapshot in its place, together with the kernel that snapshot was booted with.
