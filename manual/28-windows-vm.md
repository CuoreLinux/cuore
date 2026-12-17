# Windows VM

Cuore can run Windows in a virtual machine inside Docker. Install it with _Install > Windows_ in the Cuore menu (`Super + Space`); Docker comes with it.

Your computer needs KVM virtualization, which most have; it's sometimes switched off in the firmware settings, and the installer says so if it is. You'll also want the disk space: whatever you give Windows, plus about 10GB for the image itself.

The installer asks how much RAM, how many CPU cores, and how much disk to hand over (at least 64 GB is advisable), then for a Windows username and password. Leave those blank and you get `docker` / `admin`. The download takes a while, 10 to 15 minutes is normal, and you can follow the progress in the browser at `http://127.0.0.1:8006`. The browser prompts for the same username and password before opening the console.

## Using it

Once it's installed, launch _Windows_ from the app launcher. That starts the VM if it isn't already running and connects you over RDP, full screen. Give it 15-30 seconds on a cold start.

The RDP session carries sound, your microphone, and a shared clipboard, so you can copy text between Linux and Windows. The resolution follows your window, and Cuore passes your display scaling through, so it stays sharp on a high-resolution screen.

When you close the RDP window, the VM shuts down automatically. To leave it running, for example while something works inside it, launch it with `cuore windows vm launch --keep-alive` instead.

The rest of the controls are on the same command:

```bash
cuore windows vm status    # is it running?
cuore windows vm stop      # shut it down
cuore windows vm launch    # start and connect
```

## Sharing files

The directory `~/Windows` in your home directory is automatically shared with the VM. Put files there if you want them accessible to Windows. The VM can't reach any other part of your files. Its own virtual disk is available at `~/.windows`.

Those familiar home paths stay on their own filesystems. They can also be symlinks to directories you own, which is useful when the virtual disk lives on a larger drive. The installer measures free space on the filesystem that actually contains `~/.windows`, not necessarily the filesystem containing your home directory.

Keep the disk and shared paths as separate, non-overlapping directories. Removal deliberately empties the disk directory but preserves the shared directory. Immediately before deletion, Cuore performs a bounded containment check and refuses to remove anything if that check times out or cannot prove the two trees are separate.

Before the VM starts, Cuore opens and pins those two directories, then bind-mounts the exact directory inodes onto private per-user anchors below `/var/lib/cuore/windows/mounts`. Docker only sees those root-protected anchors. This preserves custom disk locations while preventing another process running as you from swapping a checked path before the privileged container consumes it. Existing disk and shared directories are tightened to mode `0700` during migration so other local accounts cannot browse their contents.

The VM's ports are bound to localhost only, so nothing on your network can reach the Windows machine. The web console also requires the configured Windows username and password, preventing another local account from driving the VM through port 8006.

## Limits and licensing

The VM doesn't get your graphics card, so it doesn't suit gaming or video editing. It suits office apps and other Windows-only programs.

The version installed is Windows 11 Pro, unactivated. You'll need your own license key to use the gated features.

You can change the resource allocation later by re-running `cuore-windows-vm install`, which rewrites the VM's configuration from your answers. The compose file itself now lives at `/var/lib/cuore/windows/docker-compose.yml` and is owned by root — that is deliberate, so a process running as you cannot rewrite it and have the privileged bring-up mount your whole disk into the container. If you need to hand-edit it (for example to mount a USB device), edit it with `sudo` and see all the options on [the Dockur Windows project](https://github.com/dockur/windows).

To get rid of the whole thing, use _Remove > Windows_ from the Cuore menu. That deletes the VM's disk and all its data, so make sure anything you care about is out of `~/Windows` first.
