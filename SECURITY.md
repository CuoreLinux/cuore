# Security

## Reporting a vulnerability

Please report vulnerabilities privately. Do not open a public issue.

- Use GitHub private vulnerability reporting on this repository
  (**Security → Report a vulnerability**).
- Or write to <security@cuorelinux.org>.

Please include what you found, how to reproduce it, the affected version
(`cuore version`), and the impact as you see it. You can expect an acknowledgment
within 7 days and a status update at least every 14 days until it is resolved. Cuore
is a part-time project; if a fix will take longer, you'll hear why. Once a fix is
released, you'll be credited in the advisory unless you'd rather not be.

Please give us a reasonable time to fix the issue before disclosing it publicly;
90 days is the default, and we'll coordinate a date with you.

## Supported versions

Only the latest release on the stable channel gets security fixes until 1.0; fixes
reach it as a new version through `cuore update`. The edge and rc channels always carry
the newest code and get fixes first. docs/maintenance.md says how a fix is released.

| Version | Supported |
|---------|-----------|
| latest 0.x release (stable) | Yes |
| older 0.x releases | No: update to the latest |
| edge, rc | Yes, as development channels |

## Signing key

Cuore's packages, its repository and its ISOs are signed with one key:

```
5C76 BE37 3746 DACB 4B4A  40ED DD70 8E3A 1E28 8C7D
Cuore Linux package signing, expires 2028-11-18
```

The public key is `default/pacman/signing-key.asc` in this repository and in the
`cuore-keyring` package; installed systems trust it without asking a keyserver. Check
an ISO with `gpg --verify <the ISO's name>.sig <the ISO>`, after adding that key with
`gpg --import`. docs/keys.md says how the key is
kept and renewed, and what happens if part of it leaks.

## Security principles

These are requirements, not aspirations. A change that weakens one is not merged.

1. `cuore choose` runs as the normal user and refuses root. Installing and removing
   packages uses sudo through pacman (or yay, for AUR extras), only after the user
   confirmed the review, and the review says so first. Cuore never sees, stores, or
   caches a password.
2. Files are only deleted when they're provably Cuore's: web app launchers through
   Cuore's own remove command, and AI tool launchers only when a file is exactly the
   wrapper `cuore-mise-install` writes (a regular file with nothing but its
   `mise use -g` and `exec mise x` lines). Links and anything else at those paths
   are left alone.
3. The catalog ships with Cuore and is reviewed like code: its install, remove and
   check commands run as written, and a test checks every entry's shape, that each
   command it names exists, and that each package comes from the source it claims.
4. Cuore makes no network calls of its own and has no telemetry. Installing what
   the user chose downloads it: packages from the Arch repositories and Cuore's
   repository, AUR extras built on the user's computer, a web app's icon from its
   own site, and AI and developer tools through mise when they're first used.
5. Nothing changes without a confirmed review (or an explicit `--yes`), and
   `--dry-run` changes nothing.

## Threat model

- **A malicious or mistaken catalog entry** could run any command. The catalog ships
  with Cuore and changes only through reviewed commits; the tests check every entry.
- **The AUR** isn't vetted by Arch. AUR extras are labelled "built on this
  computer" in the chooser and the review, so the user knows before confirming.
- **A user's own files at a launcher's path** (their own `gh`, a linked
  `cursor-agent`): never deleted, see principle 2; tests cover it.
