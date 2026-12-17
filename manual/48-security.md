# Security

Cuore is set up so that a lost laptop or an open network doesn't put your data at risk:

1. *Disk encryption*: the installer encrypts the disk with LUKS unless you choose not to. If the computer is lost or stolen, your files can't be read without the password.
2. *A firewall, on from the start*: incoming connections are blocked, apart from the few the firewall's own stock rules let through so a network works at all: ping, the address your router hands out (DHCP), and local name and device discovery (mDNS and UPnP replies). Choosing [LocalSend](https://localsend.org/) opens its port, 53317, and removing it closes the port again. SSH is off until you turn it on with _Setup > Security > SSHD_, which opens port 22 with a limit on repeated attempts. If you choose Docker, [ufw-docker](https://github.com/chaifeng/ufw-docker) keeps your containers from being reachable from outside by accident. Docker also gets one rule of its own, so containers can ask this computer for DNS.
3. *Current software*: Cuore is built on Arch Linux, which updates continuously. Security fixes reach you with the next `cuore update`.
4. *Known sources*: packages come from Arch Linux's official repositories and Cuore's own signed repository. A few optional extras, such as some third-party browsers, come from the AUR; nothing in the base system does.

## Changing your passwords

You have two passwords on an encrypted install: the one that unlocks the drive at boot, and the one you log in and `sudo` with. Both can be changed under _Update > Password_ in the Cuore menu — _Drive Encryption_ for the first, _User_ for the second. Changing the drive password asks for the current one first, so have it handy.

## Saved passwords

Passwords that apps save for you (browser logins, mail accounts) go into a keyring. On an encrypted install the disk already protects it, so the keyring has no password of its own and nothing ever asks you for one. If you chose not to encrypt the disk, the keyring is locked with your account password instead: logging in unlocks it, and changing your password under _Update > Password > User_ changes the keyring's too. Without that, anyone holding the disk could read what it stores. The rest of an unencrypted disk can still be read by whoever has it.

## Passing on a machine you've already used

If you're handing your machine over to someone else, install Cuore again from the installer and let them choose their own account and passwords. A fresh install formats the drive and encrypts it with a new key, so nothing of yours can be read back from it.

## Passwordless sudo

Sometimes you want `sudo` to stop asking for your password, for example while an AI agent does a long stretch of system work. _Setup > Security > Passwordless Sudo_ turns the password off for 15 minutes and then puts it back automatically. Run it again before the time is up to end it early, and pass your own number of minutes, up to 1440 (a day), with `cuore-sudo-passwordless 30` if 15 isn't enough. The time limit is part of the rule itself, so it ends on time even if the computer was asleep in between, and a restart removes the rule as well.

While it's on, any program running as your user can do anything as root without asking. Turn it on only for as long as you need it.

## Signing key

Cuore's ISOs and packages are signed with Cuore's own key:

```
5C76 BE37 3746 DACB 4B4A  40ED DD70 8E3A 1E28 8C7D
```

The `cuore-keyring` package carries it, and is how any future key change reaches you.
Every ISO has a `.sig` file next to it, at the same address with `.sig` added: check the
download with `gpg --verify` before you write it to a USB stick.
