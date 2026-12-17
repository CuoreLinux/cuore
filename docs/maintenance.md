# Maintaining Cuore

How Cuore is released, kept working on a changing Arch Linux, and fixed when something
breaks (DECISIONS.md D157 and after). The update itself, as a user sees it, is in
docs/update-process.md and docs/rollback.md.

## How a change reaches people

| Channel | What it holds | How it gets there |
|---|---|---|
| edge | `distro` as it is, `0.1.0devN` | cuore-pkgs' Release workflow, on every push to cuore-pkgs `main` and to cuore `distro` |
| rc | a tagged release being checked | the Release workflow, run by hand from a tag |
| stable | the same files rc had | the Promote workflow, by hand, after a week |

Packages live as GitHub releases of cuore-pkgs (`edge-x86_64`, `rc-x86_64`,
`stable-x86_64`), signed with Cuore's key (docs/keys.md). An installed system follows
one channel (`cuore channel`).

The version comes from cuore's `version` file and its tags (cuore-pkgs' `bin/pkgver`):
a commit tagged `v0.1.0` builds as `0.1.0`, `v0.1.0-rc1` as `0.1.0rc1`, anything else as
`0.1.0devN`. pacman orders them dev < rc < release.

## Releasing a version

1. In cuore, on `distro`: make sure `CHANGELOG.md`'s top section is the version in
   `version` and says what changed; date it (`## 0.1.0 (2026-11-02)`).
2. Tag and push:

   ```sh
   git tag -a v0.1.0 -m "Cuore 0.1.0"
   git push origin v0.1.0
   ```

3. Build it to rc: cuore-pkgs, Actions, Release, Run workflow, channel `rc`, ref
   `v0.1.0`.
4. Check rc in the VM, in cuore-iso:

   ```sh
   gh release download rc-x86_64 --repo CuoreLinux/cuore-pkgs --dir /tmp/rc
   gh release download stable-x86_64 --repo CuoreLinux/cuore-pkgs --dir /tmp/stable
   bin/cuore-iso-make --repo /tmp/stable --repo-key ../cuore/default/pacman/signing-key.asc --no-boot-offer
   CUORE_INTEGRATION_UPDATE_REPO=/tmp/rc make vm-test
   ```

   That installs the current stable release and runs every scenario: the installed
   system, a desktop login with no shell errors, and the update to rc with
   `cuore update -y`, a snapshot, and a restart. Then build an ISO from rc itself
   (`--repo /tmp/rc`) and run `make vm-test` on it, so a fresh install is checked too.
   Before the first release there is no stable; check the rc ISO alone.
5. Wait a week on rc. Fix anything found with a new version (`v0.1.1`), not by moving
   the tag.
6. Promote: cuore-pkgs, Actions, Promote, Run workflow. It copies rc to stable
   without rebuilding, after checking every signature.
7. Start the next version: set `version` to the next one (`0.1.1`), and add a
   `## 0.1.1 (unreleased)` section at the top of `CHANGELOG.md`. Push. Development
   builds now sort after the release.

Tags `vX.Y.Z-rcN` are for builds before a version is final (the first release's dry
run). Promote refuses them unless `--allow-candidate` is given, so stable only ever
carries releases.

## The routine

| When | What | Where |
|---|---|---|
| Nightly | Arch check: an ISO from today's Arch, installed and checked in a VM | cuore-iso, Arch check workflow; an `arch-check` issue when it fails |
| 1st of the month | Upstream review: what upstream changed since the last review | cuore, Upstream review workflow; an `upstream-review` issue (docs/upstream.md) |
| 2nd of the month | Key expiry: from three months before | cuore-pkgs, Key expiry workflow; a `signing-key` issue (docs/keys.md) |
| Every release | rc, the VM check, a week, stable | this page |
| Daily | Arch drift: has Arch released or rebuilt a package that Cuore patches (below) | cuore-pkgs, Arch drift workflow; an `arch-drift` issue |

Scheduled workflows run from each repository's default branch. Each one re-enables
itself when it runs, so GitHub's 60-day rule for repositories without commits doesn't
stop it; if one is ever off, `gh workflow enable <file> --repo CuoreLinux/<repo>`.

## The login manager is our build

Cuore installs `cuore-sddm`, Arch's `sddm` with one upstream fix (D212). Arch's package
is not installed, so pacman never says when Arch moves on. The Arch drift workflow in
cuore-pkgs asks Arch every day (`bin/arch-drift`, D214) and opens an `arch-drift` issue
when Arch's `sddm` is no longer the `pkgver` and `pkgrel` in
`pkgbuilds/cuore-sddm/PKGBUILD`. A rebuild counts: it can be a security fix, or Qt
changing under it. When Arch does not answer, the run fails and no issue is opened.
Run `bin/arch-drift` by hand before a release too.

- Arch has a newer build of the same sddm version: copy Arch's PKGBUILD again, keep
  the package name, the `provides`, `conflicts` and `replaces` lines and the second
  cherry-pick in `prepare()`, and rebuild.
- Arch has an sddm release that contains upstream commit `da0b64d` ("greeter: Don't
  quit when the last window closes"): the package has done its work. Put `sddm` back
  in `install/cuore-base.packages`, add a migration that installs it in place of
  `cuore-sddm` and keeps the settings files as `migrations/1797447057.sh` does, and
  drop the PKGBUILD.

## When Arch breaks Cuore

The `arch-check` issue links the run; its artifacts hold the screenshots, the install
log and the shell's log.

1. Reproduce it: build an ISO with `make iso CHANNEL=edge` (or the run's own steps)
   and run `make vm-test`, or update an installed VM. Arch's change is usually in the
   package list of the day (`pacman -Qu` on a VM from the week before shows it).
2. Fix it in cuore, with a test that fails without the fix, like any change. If upstream
   fixed the same thing, bring it in with `tools/upstream-pick` instead (docs/upstream.md).
3. Push to `distro`: edge gets it. Check edge in the VM.
4. Release it as the next patch version (`v0.1.1`), following the steps above. When
   stable systems are broken now, don't wait the week: promote once the VM check passes,
   and say so in the changelog.
5. Tell people: comment on the `arch-check` issue and post in
   Discussions what broke, who is affected, and that `cuore update` fixes it; a system
   that no longer starts can boot the snapshot from before the update (docs/rollback.md).

The issue closes itself when the next check passes.

## Labels

| Label | Repository | For |
|---|---|---|
| `bug` | all | set by the bug report form |
| `hardware` | cuore | a problem on one kind of computer or device |
| `update` | cuore | a problem during or after `cuore update` |
| `installer` | cuore-iso | the ISO and its installer |
| `packaging` | cuore-pkgs | package builds and the repository |
| `arch-check` | cuore-iso | opened and closed by the Arch check |
| `upstream-review` | cuore | opened by the Upstream review |
| `signing-key` | cuore-pkgs | opened by the Key expiry check |

Questions, ideas and app suggestions go to Discussions (CONTRIBUTING.md).

## Secrets

| Secret | Repository | What it is | Made by |
|---|---|---|---|
| `CUORE_SIGNING_KEY` | cuore-pkgs | the signing subkey | `bin/make-release-key`, docs/keys.md |
| `CUORE_PKGS_DISPATCH` | cuore | a token that starts cuore-pkgs' Release workflow on every push to `distro` | by hand, below |

The token is a fine-grained personal access token (GitHub, Settings, Developer
settings, Fine-grained tokens), with CuoreLinux as the resource owner, only
`cuore-pkgs` as the repository, and Contents set to read and write.

Add it under the repository's Settings, Secrets and variables, Actions. Give it an
expiry and renew it before then.
