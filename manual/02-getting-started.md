# Getting Started

Cuore is installed from an ISO. You can choose a full-disk install, which uses the whole drive, or a free-space install, which puts Cuore in the unallocated space on a drive, next to Windows or another system (see [dual-boot install](50-dual-boot-install.md); BitLocker in Windows has to be off first). Either way the disk is encrypted unless you choose otherwise, and a full-disk install erases the drive, so make a backup first.

Download the Cuore ISO from [the releases page](https://github.com/CuoreLinux/cuore/releases) first, put it on a USB stick (use [balenaEtcher](https://etcher.balena.io/) on Mac/Windows or [caligula](https://github.com/ifd3f/caligula) on Linux), and boot off the stick.

_Turn off Secure Boot in your computer's firmware settings first: Cuore's boot loader isn't signed for it yet._

The installer then asks a few questions, one screen each: keyboard, language and region, your account, the computer's name, time zone, the disk and encryption, a terminal, a theme, text and pointer size, and any extras you want. Every screen works from the keyboard, and Esc goes back one. A summary shows everything before anything is written to the disk. The installation itself takes from about a minute on a fast computer to five minutes on an older one.

### Use a wired or 2.4 GHz keyboard

The disk password is typed before Bluetooth has started, so a Bluetooth keyboard can't type it, just as it can't open a PC's firmware settings. Use a keyboard with a cable or a 2.4 GHz receiver.

### Installing for someone else

If you're setting up a machine for someone else, let them sit with you for the installer: their name, password and disk password are theirs to choose, and it only takes a few minutes.

### Unattended installs

The ISO can also install completely on its own — no keyboard, no wizard — when it's handed its configuration on a second drive. That's the way to treat Cuore as a base image for VMs and fleet machines. See [unattended installs](51-unattended-installs.md).

### No-encryption installations

Encryption is the first choice on the encryption screen, because it keeps your files safe if the computer is lost or stolen. For a computer that stays somewhere safe, or a test install with nothing private on it, choose _Don't encrypt the disk_ on the same screen.

### Help if you're stuck

If you get stuck, ask in [the discussions](https://github.com/CuoreLinux/cuore/discussions). Everyone is welcome, and no question is too small.
