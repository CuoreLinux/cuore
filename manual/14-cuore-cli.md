# Cuore CLI

Cuore is usually controlled through the hotkeys and the Cuore menu (`Super + Space`). But you can also control it through the `cuore` CLI. This is particularly helpful when you're having an AI agent work with you on customization or configuration.

The CLI has access to all the internal tooling that is used both via the menu and otherwise. You can see everything that's available by running `cuore` in the terminal.

It looks something like this:

```
~ ❯ cuore
Cuore command center

Usage:
  cuore <command> [args...]
  cuore commands [--all] [--json] [--check]
  cuore <group> --help
  cuore <group> <command> --help

Common commands:
  cuore update              Update Cuore and system packages
  cuore theme list          List available themes
  cuore theme set <name>    Apply a theme
  cuore font list           List available fonts
  cuore screenshot          Take a screenshot
  cuore debug               Print debugging information

Groups:
  agent          AI coding agent usage data
  audio          Audio input and output controls
  bar            Cuore shell bar layout and settings
  battery        Battery status helpers
  bluetooth      Bluetooth device controls
  branch         Cuore git branch management
  branding       About and screensaver branding
  brightness     Display and keyboard brightness
  capture        Screenshots and screen recording
  channel        Cuore release channel management
  clipboard      Clipboard helpers
  cmd            Command and shortcut helpers
  config         System configuration helpers
  debug          Diagnostics and support logs
  ...
```

And you can dive deeper on every group:

```
~ ❯ cuore capture
Capture commands — Screenshots and screen recording:
  cuore capture qr                                                                                                                                                                                                       Decode a QR code from a screenshot region
  cuore capture screenrecording [--fullscreen] [--with-desktop-audio] [--with-microphone-audio] [--with-webcam] [--webcam-device=<device>] [--webcam-size=<small|medium|large>] [--resolution=<size>] [--stop-recording]  Start or stop screen recording
  cuore capture screenrecording with webcam                                                                                                                                                                              Pick a webcam and start a screen recording with it
  cuore capture screenshot [smart|region|windows|fullscreen] [slurp|copy|save] [--editor=<name>]                                                                                                                         Take a screenshot
  cuore capture text                                                                                                                                                                                                     Extract text from a screenshot region with OCR
  cuore capture webcam resize <smaller|larger|reset|small|medium|large>                                                                                                                                                  Resize the active webcam recording overlay
```

Every command takes `--help` too, whether you ask a whole group (`cuore capture --help`) or a single command (`cuore capture screenshot --help`).

### Opening the menu from the terminal

The Cuore menu is scriptable as well, which is handy for your own keybindings. `cuore menu` opens it at the root, and you can jump straight to any point in the tree by naming it: `cuore menu summon style.theme` goes right to the theme picker, `cuore menu toggle system` opens the system menu and closes it again if it's already up, and `cuore menu close` puts it away.
