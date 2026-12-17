# System snapshots

Cuore takes a snapshot of the system before every update. To take one yourself, run `cuore-snapshot create`.

A snapshot holds the system: programs, settings in `/etc`, and everything else outside your home folder. Your home folder (`/home`) is kept apart, so going back to a snapshot undoes a broken update but doesn't bring back deleted personal files, and your settings in `~/.config` stay as they are.

### Going back to a snapshot

1. Restart the computer. The boot menu shows for a few seconds: press an arrow key to stop the countdown.
2. Choose **Snapshots**, then the snapshot you want (the date and time are shown) and its `linux` entry.
3. Unlock the disk and log in. The system runs from a temporary copy of the snapshot: changes are lost at the next restart.
4. A notice says which snapshot is running. To keep it, click the notice or run `cuore-snapshot restore`, and follow the prompts. The system you left is kept as a snapshot, so you can go back to it the same way.

If you only wanted to look, restart without restoring and the current system starts again.

### Skipping the boot menu

To start straight at the disk password screen, run _Setup > Direct Boot_ in the Cuore menu. It adds an EFI entry that starts Cuore directly, without the Limine boot menu. To reach a snapshot then, pick Limine from your computer's firmware boot menu first. Run _Setup > Direct Boot_ again to remove the entry. Some firmware handles custom EFI entries badly, so Direct Boot doesn't run on American Megatrends or Apple firmware.
