# Release checklist

The steps for a Cuore release with an ISO, in order. Releases in between follow
docs/maintenance.md.

## Before the release

- [ ] ROADMAP.md's "Before the first release" list is done, apart from this one.
- [ ] `CHANGELOG.md`'s top section is `version` (0.1.0), dated, and says what is in it.
- [ ] SECURITY.md has the signing key's fingerprint and the supported versions, and
      names how to report (GitHub's private reporting and the security address).
- [ ] `v0.1.0` is tagged on `distro`, built to rc, and checked in the VM: a fresh
      install from an ISO built from rc (`make vm-test`, every scenario passes) and the
      screenshots: installer, chooser, desktop, launcher, a theme switch, Super + K.
- [ ] rc has run a week without problems, then Promote puts it on stable.
- [ ] `tools/package-names check` passes on a computer with current package
      databases and the network: every package Cuore installs is still in the
      repository it is installed from. Commit the rewritten
      `tests/package-names.tsv`.
- [ ] The release ISO is built from the published stable packages, never from
      `cuore-pkgs/out` (which `make iso` uses only when given `REPO=`, and which holds
      development builds that trust the development key), from a clean cuore-iso checkout
      (`git status` shows nothing), then signed, with checksums:

      ```sh
      cd ../cuore-iso && git status --short   # must print nothing
      gh release download stable-x86_64 --repo CuoreLinux/cuore-pkgs --dir /tmp/stable
      ../cuore-pkgs/bin/check-signatures ../cuore/default/pacman/signing-key.asc /tmp/stable
      bin/cuore-iso-make --no-boot-offer --no-cache --repo /tmp/stable --repo-key ../cuore/default/pacman/signing-key.asc
      make vm-test    # "Cuore's key on this system" must be the release key
      cd release
      iso=$(ls -t cuore-*.iso | head -n 1)
      sha256sum "$iso" >"$iso.sha256"
      gpg --homedir ~/.local/share/cuore-release-signing --detach-sign -u 5C76BE373746DACB4B4A40EDDD708E3A1E288C7D "$iso"
      ```

- [ ] The stable channel's package list is signed by the current key:
      an ISO points at stable, and pacman refuses a list signed by a retired key, so
      no extra installs and `cuore update` fails. Check after Promote:

      ```sh
      gh release download stable-x86_64 --repo CuoreLinux/cuore-pkgs --dir /tmp/stable
      ../cuore-pkgs/bin/check-signatures ../cuore/default/pacman/signing-key.asc /tmp/stable
      ```

- [ ] A last install from that exact ISO, with screenshots, with one extra ticked: it
      is installed, and `sudo pacman -Sy` works on the installed system.
- [ ] The ISO's home is ready (D178): a Cloudflare R2 bucket with public access on a
      short address, and an R2 API token with write access to that bucket only, kept off
      the repositories and never committed.

## Releasing

- [ ] In each repository, Settings, Code security: switch on private vulnerability
      reporting.
- [ ] Switch on reported content (D142) and, in `cuore`, Discussions, with categories
      for questions, ideas and app suggestions (CONTRIBUTING.md points there).
- [ ] Upload the ISO with its `.sig` and `.sha256` to R2, put the `.sig` and `.sha256`
      on the GitHub release too, point the manual's getting-started page at the R2
      address, and check the download and signature from another computer.
- [ ] The Arch check runs nightly (`cron` in cuore-iso's arch-check.yml).
- [ ] Publish to the AUR, if wanted.
- [ ] Announce it.

## Afterwards

- [ ] Start the next version: `version` to 0.1.1, a new top section in `CHANGELOG.md`.
- [ ] Watch the first issues and the first Arch check.
