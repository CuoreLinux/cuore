# Testing Cuore

Cuore changes people's systems, so nothing here runs an installer, `pacman` or
`snapper` on a developer's machine. There are three layers.

## 1. Our tests (`make test-local`)

`tests/all` runs our own tests. They use throwaway folders and fake commands, so
they are safe anywhere. They cover the rebrand and upstream-pick tools,
`install.sh` (in `--dry-run`, with fake disk tools), branding and themes, the
system-only base, the firewall, package channels, signing and logs.

`make lint` checks our scripts with ShellCheck and shfmt, and runs ShellCheck on every
script in the repository against `tests/shellcheck-baseline.txt` (`tools/shellcheck-all`;
`--update` rewrites the baseline after a deliberate change). `make security` scans the
tree and its history for secrets.

## 2. Upstream's suite, in a container (`make test`)

`make test` builds an Arch Linux container (rootless podman) and runs our tests
plus upstream's suite (`test/all`) inside it, without network. Upstream's suite
also fails a known set of files in a container (no `updatedb`, no package
repository checkout, no real hardware). DECISIONS.md D70 explains how results are
judged: no test file may fail that doesn't also fail on unmodified upstream.

## 3. A real install in a VM (`tools/vm/`)

The only place Cuore is installed for real. It needs QEMU, OVMF (`edk2-ovmf`) and
KVM, and a package repository built by `cuore-pkgs/bin/build`.

    tools/vm/install                 # Arch ISO -> encrypted Arch -> install.sh
    tools/vm/install --choose        # ... showing the chooser during the install
    tools/vm/install --choices zed,firefox   # ... installing those extras unasked
    tools/vm/install --choose --window       # ... in a window, choosing yourself
    tools/vm/run start               # boot it headless
    tools/vm/run window              # or boot it in a window, to use it yourself
    tools/vm/run unlock              # type the disk password
    tools/vm/run keys meta_l-spc     # press keys (QEMU's names)
    tools/vm/run hold meta_l         # hold keys down (then: let-go meta_l)
    tools/vm/run point 960 540       # put the pointer there (USB tablet)
    tools/vm/run shot desktop        # screenshot to test/vm/work/shots/
    tools/vm/run console CMD         # run a command over the serial console
    tools/vm/run stop

`tools/vm/install` boots the official Arch ISO (download it and verify its
checksum and signature into `test/vm/work/` first) with an extra `script=`
parameter. The live system runs `tools/vm/autoinstall.sh`: a minimal Arch install
on LUKS2 and btrfs with Limine, then `install.sh` with the local packages, served
only on 127.0.0.1. Everything it does is logged to `test/vm/work/install-serial.log`.

With `--choose` the install waits at the chooser, as the ISO will: drive it with
`tools/vm/run keys` and `tools/vm/run shot` while `tools/vm/install` runs in another
terminal.

Boot with `CUORE_VM_SERIAL=0 tools/vm/run start` for screenshots: with a serial
port the kernel adds a serial console, and the boot splash then falls back to text.

The VM uses a 2D virtio GPU in both phases: QEMU can't capture an accelerated
display headless, and the initramfs needs the same GPU driver at install and at
boot for the splash to show.

The ISO is built in the `cuore-iso` checkout with `make iso` (rootless podman, D110)
into its `release/` folder, and `bin/cuore-iso-boot release/<name>.iso` boots it in a
window with a fresh disk. `make vm-test` there installs the newest ISO without anyone at
the keyboard: a small drive labelled `cidata` carries the answers the installer's screens
would collect (encrypted by default; `ENCRYPT=false`, `EXTRAS=helix,zed` and `ISO=` change
that), the VM types the disk password at boot, and `test/integration.d/installed-test.sh`
checks the installed system over SSH. Its disks and screenshots stay in `test-runs/`.

To check an update and a rollback, boot the installed disk again (`test/integration
ISO <scenario> --reuse-base` boots a throwaway copy of it), build newer packages with
`cuore-pkgs/bin/build`, serve that folder on 127.0.0.1, and point the guest's
`[cuore]` server at `http://10.0.2.2:<port>`. Then run `cuore update` in a terminal on the desktop, restart, and follow
docs/rollback.md from the boot menu.

Each milestone ends with an install like this and screenshots of the installer,
the chooser, the desktop, the launcher, a theme switch and Super + K.
