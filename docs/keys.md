# Cuore's signing key

Every Cuore package, the repository database and every ISO are signed with one key
(DECISIONS.md D133, D134). This page says how to keep it valid, and what to do if part of
it leaks.

## The key

| | Fingerprint | Expires |
|---|---|---|
| Main key (certifies only) | `5C76BE373746DACB4B4A40EDDD708E3A1E288C7D` | 2028-11-18 |
| Signing subkey | `48FDB02A891047744B449F5A9F9BEC70953A53E2` | 2028-11-18 |

- The main key is kept offline, on one computer, behind a passphrase. cuore-pkgs'
  `bin/make-release-key` puts it in `~/.local/share/cuore-release-signing` and a backup
  with a revocation certificate in `~/cuore-release-key-backup/`: copy that folder to
  storage kept somewhere else. Never delete either folder.
- **Keep the passphrase in a password manager.** Without it the key can't be renewed and
  its subkey can't be replaced; the only way on is a new key that every system has to
  trust again (DECISIONS.md D192).
- CI holds the signing subkey alone, as the `CUORE_SIGNING_KEY` secret of
  `CuoreLinux/cuore-pkgs`. It can sign but can't make or revoke keys.
- Systems trust the main key (`pacman-key --lsign-key`), so they trust any subkey it
  certifies. The public key ships in two places, which must always match:
  `cuore/default/pacman/signing-key.asc` (with its fingerprint in `signing-key`) and the
  `cuore-keyring` package (`cuore-pkgs/pkgbuilds/cuore-keyring/cuore.gpg`).
- A key that was given up goes into the `cuore-keyring` package: its fingerprint in
  `cuore-revoked` and its public half in `revoked.gpg`, which the package ships in the
  same keyring so that pacman-key can disable it (DECISIONS.md D198). Both files are
  empty today: no key that a published system trusted has been given up (D216).

cuore-pkgs' Key expiry workflow checks the date every month and opens an issue labelled
`signing-key` three months before it. `bin/key-expiry` in cuore-pkgs says the same
locally.

## Renewing before it expires

Do this when the issue opens, and at least a few weeks before the date. A system only
learns the new date through an update signed while the key is still valid; a system that
hasn't updated by the expiry date has to add the key by hand (see the end of this page).
The key stays the same, so nobody has to trust anything new.

```sh
K=~/.local/share/cuore-release-signing
MAIN=5C76BE373746DACB4B4A40EDDD708E3A1E288C7D
SUB=48FDB02A891047744B449F5A9F9BEC70953A53E2

# 1. Two more years for the main key and the signing subkey (asks for the passphrase).
gpg --homedir "$K" --quick-set-expire "$MAIN" 2y
gpg --homedir "$K" --quick-set-expire "$MAIN" 2y "$SUB"

# 2. The public key, where it ships (run from a folder beside both checkouts).
gpg --homedir "$K" --armor --export "$MAIN" >../cuore/default/pacman/signing-key.asc
gpg --homedir "$K" --export "$MAIN" >../cuore-pkgs/pkgbuilds/cuore-keyring/cuore.gpg

# 3. CI's copy of the subkey, with the new date.
gpg --homedir "$K" --batch --armor --export-secret-subkeys "$SUB!" |
  gh secret set CUORE_SIGNING_KEY --repo CuoreLinux/cuore-pkgs

# 4. A refreshed backup.
gpg --homedir "$K" --armor --export "$MAIN" >~/cuore-release-key-backup/cuore-release-public.asc
```

5. In cuore-pkgs, set `cuore-keyring`'s `pkgver` to today's date and update its
   checksums (`updpkgsums` in the package folder, or `makepkg -g`). Update the expiry date
   in this page's table.
6. Commit both repositories, check that `bin/key-expiry` shows the new date, and
   release as usual (docs/maintenance.md): the new `cuore-keyring` reaches every system
   with the next update.

## If the signing subkey leaks

For example, the `CUORE_SIGNING_KEY` secret is exposed. Whoever has it can sign
packages that systems trust, so act at once.

1. Delete the `CUORE_SIGNING_KEY` secret (cuore-pkgs, Settings, Secrets) so CI stops
   signing.
2. Revoke the subkey and make a new one, on the computer that holds the main key. cuore-pkgs'
   `bin/rotate-signing-subkey` does this step and the next on a copy of the key, and
   changes nothing if the passphrase is wrong; by hand it is:

   ```sh
   gpg --homedir "$K" --edit-key "$MAIN"
   #   key 1, revkey, answer the questions, then save
   gpg --homedir "$K" --quick-add-key "$MAIN" ed25519 sign 2y
   NEW=$(gpg --homedir "$K" --list-keys --with-colons "$MAIN" | awk -F: '/^fpr/ { print $10 }' | tail -n 1)
   gpg --homedir "$K" --batch --armor --export-secret-subkeys "$NEW!" |
     gh secret set CUORE_SIGNING_KEY --repo CuoreLinux/cuore-pkgs
   ```

3. Export the public key to both places, as in step 2 of the renewal; it now holds the
   revoked subkey and the new one. Bump `cuore-keyring` as in step 5.
4. Build and publish the new `cuore-keyring` to every channel at once. Systems don't
   know the new subkey yet, so this one package has to be signed with the old subkey,
   one last time, on the computer that holds the main key (`bin/build --release` with `GNUPGHOME`
   holding the old subkey, before the revocation is exported). The update that installs
   it also installs the revocation, and from then on systems refuse the old subkey.
5. Rebuild and publish everything else with the new subkey (the Release workflow), and
   promote it to stable without waiting a week.
6. Tell people: a pinned issue and a Discussions announcement saying
   what leaked, from when, and to update now. Record it in DECISIONS.md.

## If the main key leaks, or is lost

The main key can't vouch for its own replacement, so this needs a new key that every
system trusts by hand. Make a new one with cuore-pkgs' `bin/make-release-key` (move the
old folders away first; it makes a key only once), revoke the old one with the
revocation certificate from the backup, put the new fingerprint in `signing-key` and the
new public key in both places, rebuild and publish everything, and tell people to run
the commands below. Record it in DECISIONS.md.

## Adding the key by hand

A system that missed a renewal, or has to move to a new main key, can add the current
key from Cuore's repository:

```sh
curl -fsSLO https://raw.githubusercontent.com/CuoreLinux/cuore/distro/default/pacman/signing-key.asc
sudo pacman-key --add signing-key.asc
sudo pacman-key --lsign-key "$(curl -fsSL https://raw.githubusercontent.com/CuoreLinux/cuore/distro/default/pacman/signing-key)"
cuore update
```

Check the fingerprint against this page, or another place you trust, before you sign it.
