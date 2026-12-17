# Instructions for AI coding sessions

These instructions are for Claude Code, but they apply to any agent or human working
on this repository.

## At the start of every session

Read PRINCIPLES.md, README.md, SECURITY.md, ROADMAP.md and docs/testing.md. Skim
DECISIONS.md from D61 on. Cuore is an Arch Linux distribution in three repositories in
the `CuoreLinux` GitHub organisation: `cuore` (the desktop; work happens on the default
branch), `cuore-pkgs` (PKGBUILDs and `bin/build`, a sibling checkout at `../cuore-pkgs`)
and `cuore-iso` (the installer image).

## How to work

- Every change comes with tests (`tests/all` lists ours; upstream-style tests go in
  `test/shell.d/`). When a check is added, break the script on purpose once to see the
  test fail, then restore it.
- A change is done when `make lint`, `make test` and `make security` pass. Report the
  real results, failures as plainly as successes.
- A bug, a feature or an open question gets an issue in the repository it belongs to,
  with what happens, where it was found and what closing it needs. A commit that works
  on one names it (`Refs #N`, or `Fixes #N` when it closes it). Never put a secret, a
  personal detail or an unfixed security hole in an issue.
- Add a DECISIONS.md entry when something is decided or changed; never edit old
  entries. Keep README.md in sync with what the product does. Docs are neutral and
  welcoming.

## Hard rules

- Never break the principles. If a task seems to need it, stop and ask.
- **Never run the installer, `install.sh`, the ISO, `cuore`, migrations, `pacman` or
  `snapper` for real on the computer you are working on.** Tests use fake commands in a
  throwaway HOME or an Arch container. Installs happen only in a QEMU VM (UEFI with
  OVMF, encrypted disk). The ISO is built inside a container, never with root on the
  host. Installing build tools on the host is its owner's call: ask.
- **Never guess upstream's behaviour.** Check it in upstream's source at the version in
  `UPSTREAM`, and say which version.
- Nothing users can see names the project Cuore was forked from: not the system, the
  ISO, the packages, README, or the website. NOTICE keeps upstream's copyright and
  permission notices, as the MIT licence requires. Only developer files (`UPSTREAM`,
  `DECISIONS.md`, `docs/upstream.md`, `tools/rebrand`, `tools/upstream-pick`) name
  upstream, and none of them is packaged. Renames go through `tools/rebrand`, never by
  hand.
- Upstream fixes come in through `tools/upstream-pick`, one commit each, naming the
  upstream commit (docs/upstream.md).
- No dependency on upstream's infrastructure. Packages come from the official Arch
  repositories or Cuore's own signed repository.
- No new dependency or package source without a DECISIONS.md entry.
- Never commit secrets, and never commit a signing key's secret half.
- Nothing personal goes into a tracked file: no private address, no serial number, no
  path into a home folder. `tools/private-terms`
  checks for what its list holds; the rule covers more than the list.

## Practical notes

- **Run checks after staging.** `tools/rebrand --check` and the secret scan only see
  files git tracks: `git add` first, then `make lint`, `bash tests/all`, then commit.
- **Upstream's suite** runs only in the container (`make test`). It is judged against
  `tests/upstream-known-failures.txt` (D70, D83): a new failing file is ours to fix.
- **Packaged files need a package rebuild.** Anything under `bin/`, `default/`,
  `install/`, `config/`, `shell/` or `themes/` reaches a VM only through
  `../cuore-pkgs/bin/build cuore-settings cuore`. `install.sh` and `tools/vm/` come from
  the checkout.
- **The VM:** `tools/vm/install` (watch `test/vm/work/install-serial.log`), then
  `CUORE_VM_SERIAL=0 tools/vm/run start`, `tools/vm/run unlock`, `keys`, `type`,
  `shot NAME`. Boot with the serial port (the default) to log in over
  `tools/vm/run console`; the splash only shows without it. The VM's throwaway
  credentials are in `tools/vm/install`; its keyboard is US, so they are letters only.
  `tools/vm/install --choose` waits at the chooser, `--choices a,b` runs unattended.
- **gh:** always pass `--repo CuoreLinux/<repo>`. A checkout with an `upstream` remote
  makes gh default to that remote's repository.
- **A missing fake runs the real command.** `PATH="$fakes:$PATH"` falls through to the
  host's real `yay`, `pacman` and `sudo` for anything not faked. Tests of commands that
  install or remove anything run with a PATH of their fakes plus symlinks to the few
  basic tools they need (see `test/shell.d/aur-packages-test.sh`), and fake `sudo` to
  fail loudly.
- **Single-quoted code blocks.** The privileged part of `cuore-plymouth-set` and the
  container script in `../cuore-pkgs/bin/build` are single-quoted strings: no
  apostrophes in comments there.
- **Upstream's installers assumed its own package server.** Packages only in the AUR go
  through `cuore-pkg-aur-add`; no `-git` packages; `test/shell.d/aur-packages-test.sh`
  and `tests/aur-only-packages.txt` guard it.
- **Driving an installed ISO system** (D140): `test/integration ISO <scenario>
  --reuse-base` boots a throwaway copy of the last `make vm-test` disk; QMP `screendump`
  and `send-key` drive it. The disk password prompt comes a few seconds after the boot
  menu: wait for it before typing.
- **Upstream's preinstall assumptions** turn up as failures once apps are choices
  (Docker units, default browser, AI tool folders). Fix them so they check whether the
  app is installed, with a test both ways, never by adding the app back.

## Conventions

- Bash, `set -euo pipefail`, shellcheck and shfmt clean (`make lint`), two-space indent
  like upstream. Our own tests are listed in `tests/all` and `OUR_SCRIPTS` in the
  Makefile.
- Catalog descriptions have no commas (gum's `--selected` splits on them).
- Exit codes: 0 ok, 1 error, 2 usage.
- CI: actions pinned to commit SHAs, `permissions: {}` at the top.
- Commit messages: imperative subject line, body explaining why.
