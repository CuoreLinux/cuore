# Changelog

What changed in each version of Cuore. `cuore update` links here before it starts.
The newest version is at the top; the version being worked on is marked
_unreleased_ (docs/maintenance.md says how a version is released).

## 0.1.0 (unreleased)

The first version.

### Installing

- A guided installer on the ISO: keyboard, language and region, account, computer
  name, time zone, disk and encryption (the whole disk, or free space next to
  Windows), terminal, theme, text and pointer size, and extras, then a summary
  before anything is changed.
- The disk is encrypted with LUKS unless you choose not to; btrfs, Snapper and the
  Limine boot menu are set up for snapshots.
- Unattended installs from a `cidata` drive.
- Every screen works from the keyboard alone, and can be translated.
- The password must have at least 8 characters.

### Your choice of apps

- Nothing is preinstalled besides the terminal you pick. Browsers, editors, apps,
  web apps, AI tools, developer tools and games are all unticked choices, during
  install and later with `cuore choose` (_Install > Choose Extras_).
- The firewall opens a port only for an app you chose, and closes it when the app
  goes.

### The desktop

- Hyprland with a Quickshell bar, launcher, menus, notifications and lock screen.
- 14 themes, all Cuore's own: Cuore, Cuore Light, Battito, Battito Light, Bosco,
  Glicine, Laguna, Limone, Notte, Sabbia, Terracotta, Viola Blu, and High Contrast
  Dark and Light. Each drawn theme has four backgrounds to switch between
  (`Super + Ctrl + Space`), drawn without visible bands for large screens. A system on a theme that no longer ships moves to Cuore.
- _Style > Make Theme_ (`cuore theme make`) builds a theme of your own from one color
  or from a picture, with readable colors and a background.
- Text and pointer size from the installer or the bar's display button.
- Quick Settings, the sliders icon at the right end of the bar: Night Light, Do Not
  Disturb, Stay Awake and Window Gaps, and on a laptop the touchpad, natural
  scrolling, the workspace swipe and the battery percentage. A mode that is on shows
  a mark next to the clock.
- On a touchpad, scrolling is natural and three fingers up show the workspace
  overview. A three-finger sideways swipe between workspaces is a switch, off until
  you turn it on.
- Fixes for known faults apply by themselves on the hardware that has them: the slow
  wake of the ThinkPad T14s Gen 2a, and a keyboard light that went out after sleep.
  _Remove > Hardware_ takes them out.
- After sleep the lock screen lights by itself when the lid opens; it no longer waits
  for a key.
- Fingerprint setup (_Setup > Security > Fingerprint_) installs its packages from Arch
  Linux; it asked for one no repository had and stopped before enrolling.
- Several screens: _Setup > Monitors > Arrange Screens_, also in the bar's display
  panel, shows them as a map to drag into place. Each screen has its own scale, and a
  screen plugged in for the first time gets a scale that fits its size. Scales and
  places are remembered for each set of screens and come back when that set is
  connected again, whichever port a screen is on.
- _Setup > Mouse and Touchpad_ sets speed, scroll speed, natural scrolling,
  acceleration, tap to click and "off while typing" without editing a file.
- Notifications: one you dismiss is gone for good; one that timed out waits in the
  list the notification key shows, until you dismiss it or clear all. Critical ones
  leave after a minute. Notifications and due reminders make a sound, with a switch
  in _Trigger > Toggle_.
- The laptop's function-row keys act: display panel, airplane-mode notice,
  notifications, dictation.
- _Setup > Ask Before Closing_: tick the apps that must not close on a slip. For
  those, `Super + W` asks "Close?" first; every other window closes at once.
- Plugging the charger in or out says so on screen, and the bar shows it at once.
- A flick on the touchpad glides in programs that glide (scroll factor 0.5).
- Fixed: buttons in panels stayed lit after the pointer left; a fast `Super + Tab`
  left the workspace switcher open; the screensaver's first animation was off-centre;
  a reminder came up to a minute late; the keyboard's own light key showed no
  indicator; the scale picker was ignored on a screen with its own rule; a changed
  login shell needed a restart.
- Hermes Desktop is no longer offered: its package is in no repository. The Hermes
  CLI stays.
- The manual (`manual/`) describes what Cuore ships.

- The login screen comes from Cuore's own build of sddm, with an upstream fix for a
  login that stalled for half a minute and lost its desktop a minute later.

### Security

- The firewall is on from the first start and SSH is off until you switch it on.
- Saved passwords are protected by the disk's encryption, or by your account password
  when you chose not to encrypt.
- Packages and the ISO are signed with Cuore's own key; its fingerprint is in
  SECURITY.md. The key never enters the step that builds packages.
- Cuore contacts nothing you didn't ask for: no telemetry, no connectivity ping, and
  update checks only once you switch them on.
- Before this release the installer, the lock screen, the commands that run as root
  and the package pipeline were read for faults, and every security fix upstream made
  since the fork was checked against Cuore (DECISIONS.md D188 to D194).

### Updates

- `cuore update` takes a snapshot first, updates Arch Linux's packages and
  Cuore's signed packages, runs migrations, and offers a restart when needed.
- After an update you don't want, start the snapshot from the boot menu; a notice
  offers to make it permanent (docs/rollback.md).
- Three channels: edge (every change), rc (a release being checked) and stable.
- The bar's update mark also appears when Arch packages are waiting and the last full
  update is a week old. An install that fails because the package list is out of date
  says to run `cuore update` first.
- Switching to the edge or dev channel installs the packages that channel publishes.
