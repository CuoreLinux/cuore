# Hardware authentication

### Fingerprint authentication

Many laptops have a fingerprint sensor. To use it, run _Setup > Security > Fingerprint_ in the Cuore menu (`Super + Space`).

It installs the fingerprint software, records your fingerprint and checks it. You can then use your fingerprint at the lock screen (`Super + Ctrl + L`), for `sudo`, and for system prompts.

When your laptop lid is closed, the fingerprint prompt is automatically skipped, so you go straight to the password prompt instead of waiting on a sensor you can't reach. With an external keyboard and the lid open, press `Ctrl + C` at `sudo`'s fingerprint prompt to type your password instead.

You can remove the fingerprint authentication under _Remove > Security > Fingerprint_ in the Cuore menu.

### Fido2 authentication

To use a FIDO2 security key for `sudo` and system prompts, run _Setup > Security > Fido2_ in the Cuore menu (`Super + Space`). It doesn't unlock the lock screen.

You can remove the fido2 authentication under _Remove > Security > Fido2_ in the Cuore menu.
