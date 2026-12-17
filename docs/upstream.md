# Keeping up with upstream

Cuore is based on Omarchy (MIT). Cuore doesn't depend on it: nothing it ships runs,
downloads or needs anything of upstream's, and Cuore works the same if we never look at
upstream again. Upstream's changes are a source of fixes we may take, one at a time.
This page is the routine. See DECISIONS.md D61, D62, D64 and D168.

## What we take (D168)

- **Hardware fixes and security fixes, only.** A laptop quirk, a driver or firmware
  workaround, a sound or Wi-Fi fix, a hole closed: work on computers we can't test,
  done for us.
- **Not features, apps, design or behaviour changes.** Cuore's look, choices and
  defaults are its own. A feature we want is written for Cuore, the Cuore way.
- **A fix only when it applies to code Cuore still has** and doesn't break a principle.
- The monthly issue is a reminder to skim, not a job to finish: minutes, not a day.
  Skipping a month costs nothing.
- **It fades.** As Cuore's code moves away from upstream's, fewer fixes apply. When a
  review keeps finding nothing worth taking, we stop, and turn the monthly issue off.

## Upstream repositories

| Ours | Upstream |
|---|---|
| `CuoreLinux/cuore` | `https://github.com/omacom/omarchy` |
| `CuoreLinux/cuore-iso` | `https://github.com/omacom/omarchy-iso` |
| `CuoreLinux/cuore-pkgs` | `https://github.com/omacom/omarchy-pkgs` |

`UPSTREAM` records the tag and commit the fork started from.

## One-time setup

```sh
git remote add upstream https://github.com/omacom/omarchy.git
git fetch upstream --tags
```

## The monthly review

1. Fetch and list what's new since the last review:

   ```sh
   git fetch upstream --tags
   git log --oneline --no-merges <last-reviewed>..upstream/quattro -- \
     install/hardware 'bin/omarchy-hw-*' default/audio migrations
   ```

   Upstream's main branch is `quattro` (its 4.x line). Paths are upstream's, so use
   upstream's names there (`bin/omarchy-hw-*`).
   Hardware fixes, security fixes and migrations come first. Everything else is
   optional.

   The last reviewed commit is in `UPSTREAM` (`reviewed=`). Upstream copies fixes
   onto its release branches under new commit ids, so `v4.0.4..upstream/quattro`
   also lists fixes Cuore already has: before picking one, check that its change
   isn't already in the file.

   A picked migration is reviewed like any change (DECISIONS.md D137): it must run
   cleanly on a fresh install and install nothing, and an app it would install
   becomes a catalog choice instead.

2. Pick each one on its own branch:

   ```sh
   git switch -c upstream/<short-name>
   tools/upstream-pick <upstream-commit>
   ```

   The tool fetches, renames the patch with `tools/rebrand --patch`, and applies it
   with `git am -3`. The commit keeps upstream's author and message, and gains an
   `Upstream-Commit:` line. If it conflicts, resolve it like any merge, then run
   `git am --continue`.

3. Check it like any change: `make lint`, `make test`, `make security`, and
   `tools/rebrand --check`. A fix that adds a hostname, a package from upstream's
   repository, or upstream's branding has to be adapted by hand in a follow-up commit.
   It is never merged as it is.

4. Record the last reviewed upstream commit as `reviewed=` in `UPSTREAM`, so the
   next review starts there.

## What never comes in

- Anything that points at upstream's servers (`*.omarchy.org`) or trusts upstream's
  signing key.
- Preinstalled apps or anything else that breaks PRINCIPLES.md: an app upstream
  adds goes into the catalog, unticked.
- Upstream's logo, wallpapers without a clear licence, or the creator's name.
