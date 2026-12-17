# Unattended Installs

The Cuore ISO can install itself with nobody at the keyboard. If the installer finds a second drive labeled `cidata` with its configuration files, it copies them, skips the setup questions, and restarts into the finished system. The ISO is the same one as always: without such a drive, the installer asks its questions as usual.

This suits throwaway development machines: create a VM in Proxmox or with Packer, start it, and connect over SSH when it's done. `cidata` is the cloud-init `NoCloud` label, so common virtualization tools can already attach such a drive.

## The configuration files

The files are the ones the installer writes from your answers, so the easiest way to get a starting set is to do one install by hand (in a VM, for example) and copy what it wrote into `/root`:

| File | Required | Purpose |
|------|----------|---------|
| `user_configuration.json` | Yes | Disk, hostname, timezone, keyboard, the region for formats (`cuore_install.formats`, such as `sv_SE.UTF-8`; without it, formats are English (United States)), the terminal (`cuore_install.terminal`: `alacritty`, `foot`, `ghostty` or `kitty`; without it, none is installed), and the look (`cuore_install.theme`, `text_size` and `pointer_size`; without them, the `cuore` theme at text size 12 and pointer size 24) |
| `user_credentials.json` | Yes | Username and password hash |
| `user_full_name.txt` | No | Git full name |
| `user_email_address.txt` | No | Git email |
| `user_encrypt_installation.txt` | No | `true` when the configuration carries a `disk_encryption` block |
| `authorized_keys` | No | SSH public keys, one per line |

Generate the password hash for `user_credentials.json` with `openssl passwd -6 "yourpassword"`.

## SSH access

When `authorized_keys` is present, the install sets the keys up as the user's `~/.ssh/authorized_keys`, enables `sshd`, and opens the firewall for it. A normal install keeps SSH off and its port closed, so without keys an unattended machine can't be reached. The install only adds your keys; it doesn't change any other SSH setting.

## Building the cidata drive

Any filesystem with the label `cidata` works. A small ISO is the easiest:

```bash
mkdir cidata
cp user_configuration.json user_credentials.json authorized_keys cidata/
genisoimage -output cidata.iso -volid cidata -joliet -rock cidata/
```

Attach it to the VM next to the Cuore ISO. A full Proxmox example:

```bash
qm create 101 --name my-cuore \
  --bios ovmf --machine q35 --cpu host --cores 4 --memory 8192 \
  --ostype l26 --scsihw virtio-scsi-single \
  --efidisk0 local-lvm:0,efitype=4m,pre-enrolled-keys=0 \
  --scsi0 local-lvm:40,discard=on,iothread=1 \
  --net0 virtio,bridge=vmbr0 --vga virtio --serial0 socket \
  --ide2 local:iso/cuore.iso,media=cdrom \
  --ide3 local:iso/cidata.iso,media=cdrom \
  --boot order='scsi0;ide2'

qm start 101
```

The disk comes first in the boot order on purpose: the empty disk can't start, so the first boot falls through to the ISO, and later boots start the installed system.

## Two caveats

An encrypted install isn't fully unattended: someone still types the disk password at the first start. And `user_configuration.json` holds that password in plain text, so keep a cidata drive for an encrypted install as safe as the password itself.
