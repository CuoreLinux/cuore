# The Top Bar

The strip along the top of your screen is the Cuore bar. It's part of the Cuore shell, the one program that also draws the menu, the notifications, the on-screen volume and brightness, and the lock screen, so it follows your theme and its panels open at once.

It's the one part of the desktop that's always on screen, so here is what its icons do.

## What's on it by default

The bar has three sections. On the left: the Cuore logo (the menu) and the workspaces. In the center: the status indicators, the clock, the keyboard layout, and the update badge. On the right: the system tray, Bluetooth, network, audio, display, power, and Quick Settings.

Some of these only show when there's something to show: the keyboard layout when you have more than one, and the update badge after you've checked for updates and one is waiting. Weather, media and microphone widgets can be added (see below), and choosing an AI tool adds an agents widget (see [AI](17-ai.md)).

## Clicking around

Nearly every widget does something on left, right and middle click, and several respond to scrolling, so the right and middle buttons are worth trying.

| Widget | Left | Right | Middle / scroll |
| --- | --- | --- | --- |
| Menu | Cuore menu | New terminal | — |
| Workspaces | Focus that workspace | — | — |
| Clock | Calendar popup | Cycle the label format | Middle: timezone picker |
| Weather | Forecast popup | Full weather as a notification | Middle: refresh |
| Audio | Audio panel | Mute | Middle: panel · scroll: volume |
| Microphone | Mute the mic | — | Middle: audio panel · scroll: input volume |
| Network | Network panel | — | — |
| Bluetooth | Bluetooth panel | Toggle the radio | — |
| Display | Display panel | — | Scroll: brightness |
| Power | Power panel | Toggle the battery percentage | — |
| Quick Settings | Quick Settings panel | — | — |
| Media | Play/pause | Cover-art popup | Middle: next · scroll: prev/next |
| Agents | Agents panel | Launch your agent | Middle: next subscription |
| Tray | Hover to reveal the drawer | Right on the chevron to manage | — |
| Cuore update | Run the update | — | — |

Not everything in that table is on the bar at first. The weather, media (what's playing, with its track and artist) and microphone widgets are built in but off; add them as described below. The weather widget contacts a weather service, so it stays off until you add it.

## The panels

Clicking a bar icon opens a panel with sliders, lists and keyboard navigation. Each also has a hotkey:

| Hotkey | Panel |
| --- | --- |
| `Super + Ctrl + A` | Audio |
| `Super + Ctrl + W` | Network |
| `Super + Ctrl + B` | Bluetooth |
| `Super + Ctrl + D` | Display |
| `Super + Ctrl + P` | Power |
| `Super + Ctrl + Alt + D` | Calendar |
| `Super + Ctrl + 1-9` | Toggle the nth panel in the right section |

The panels are where the settings change:

- **Audio** has a master volume slider, an output-device picker, and a per-app mixer, so you can turn down one app without changing the rest.
- **Network** scans for Wi-Fi, shows signal strength, connects, and lets you pick a DNS provider.
- **Bluetooth** lists your devices with connect/disconnect and battery levels.
- **Power** shows battery stats, switches power profiles (it remembers a separate choice for battery and AC), and prints some system info.
- **Display** has brightness, text size, pointer size, screen scale, and, with more than one screen, per-screen controls. See [monitors](33-monitors.md).
- **Clock** opens a month grid with ISO week numbers and month stepping.

Every panel takes the keyboard as well as the mouse: arrows move, Return activates, Tab steps to the neighbouring panel, and Escape closes.

`Super + Ctrl + 1-9` counts panels left to right in the right section, skipping the tray since it has no panel of its own. So the number matches the icon you'd point at.

### Tailscale and Dropbox

Two more widgets appear once you install the matching service from **Install → Service**, and both do more than show a status.

The **Tailscale** panel connects and disconnects the tailnet, switches between accounts, and picks an exit node (your own machines and Mullvad regions both show up in that list). It also lists your machines, and with one selected, `s` sends files to it over Taildrop. `c` copies the machine's IP, `n` its name, and `d` its full DNS name. There's a send button on each machine row too, if you'd rather click. The same thing from the terminal is `cuore tailscale send <machine> [file...]`.

The **Dropbox** panel handles login, shows how much storage you've used, and lists recently synced files.

Removing either service takes its widget back off the bar.

## Quick Settings

The sliders icon at the right end of the bar opens Quick Settings: one panel with the switches you reach for most. Night Light, Do Not Disturb, Stay Awake and Window Gaps are always there. On a laptop you also get Touchpad, Natural Scrolling, Workspace Swipe and Battery Percentage. Click a row to flip it, or use the arrow keys and `Enter`. Every switch is also under _Trigger > Toggle_ in the Cuore menu.

## Indicators

The little cluster in the center is the indicators widget. These are status glyphs for modes you've turned on: do not disturb, night light, a queued [reminder](09-reminders.md), an active screen recording, stay awake, and [dictation](11-text-extraction-dictation.md). They light up when the mode is on, and clicking one toggles that mode. Hover the center of the bar to see the reminder, recording and dictation indicators while they are off. Night light, do not disturb and stay awake only show while they are on: you switch them on in Quick Settings.

If you'd rather they were always visible, set `alwaysShow` to `true` on the widget. And if you only care about some of them, list the ones you want in `items`: `["Dnd", "Reminder", "NightLight"]`. To have night light, do not disturb or stay awake offered on hover as well, give its entry `activeOnly: false`: `[{"id": "Dnd", "activeOnly": false}]`. You can have more than one indicators widget, so different sections can show different subsets.

## Rearranging the bar

The bar can be rearranged without opening a config file.

Grab an empty patch of the bar around the center and drag it toward another screen edge, and the bar moves there: left, right, top or bottom, with every widget adapting (side bars show icons only). A click-and-hold starts the same drag. Double-left-click that same empty space to toggle transparency. And drag any widget to reorder it or throw it into another section.

If you'd rather pick from a menu, **Style → Menu Bar** has both position and transparency.

The same things have commands, which is what you want for a [dotfiles](31-dotfiles.md) setup:

```bash
cuore bar position bottom
cuore bar transparent toggle
cuore bar move cuore.clock --section center --index 0
cuore bar set cuore.clock format "HH:mm"
cuore bar defaults          # back to the shipped layout
```

To add or remove a widget entirely, use the plugin commands. `cuore plugin list` prints every widget the shell knows about with its id, and then:

```bash
cuore plugin enable cuore.media --section center
cuore plugin disable cuore.weather
```

## Hiding the bar

`Super + Shift + Space` hides the bar and shows it again; panels and hotkeys keep working while it's hidden. It's also in the menu under **Trigger → Toggle → Menu Bar**.

## The config file

All of it is stored in `~/.config/cuore/shell.json`, under the `bar` key. Here's a trimmed version:

```json
{
  "version": 1,
  "bar": {
    "position": "top",
    "transparent": false,
    "centerAnchor": "cuore.clock",
    "layout": {
      "left": [{ "id": "cuore.menu" }, { "id": "cuore.workspaces" }],
      "center": [{ "id": "cuore.clock", "format": "HH:mm" }],
      "right": [{ "id": "cuore.audio" }, { "id": "cuore.power" }]
    }
  }
}
```

Every widget is one entry in one of the three layout lists, with its settings on that entry. The clock's `format`, `formatAlt` (what right-click cycles to), and `verticalFormat` all live right there on `{ "id": "cuore.clock" }`.

`centerAnchor` names the one center widget that gets pinned to the exact center of the screen, with the others flanking it. That keeps the clock centered as the update badge comes and goes. Set it to an empty string and the center list is just centered as a group instead.

One thing to know: **once you have your own `shell.json`, it's the one that counts**. Until you change anything, the shell reads Cuore's default file. Once you drag a widget, run `cuore bar`, or edit the file, your copy is used as it is, so widgets added to the defaults in later Cuore releases won't appear on your bar by themselves. `cuore bar defaults` puts the shipped layout back whenever you want a clean slate.

The same file also holds your idle timings at the top level, outside the `bar` key: `idle.screensaver` and `idle.lock`, both in seconds since you went idle. By default the screensaver starts after 150 seconds and the lock after 300.
