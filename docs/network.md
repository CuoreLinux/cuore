# What talks to the network, and when

Cuore makes no network connection the user didn't start or switch on (PRINCIPLES 4,
DECISIONS.md D82). There is no telemetry, no update ping and no log upload. This list is
the audit; `test/shell.d/network-choices-test.sh` and `save-log-test.sh` check the
parts that can be checked.

## Off until you switch it on

| Feature | Where to switch it on | What it contacts |
|---|---|---|
| Automatic update checks (every 6 hours, from the bar) | Setup > Update Checks | Arch Linux's mirrors and Cuore's package repository (`checkupdates`) |
| Weather in the bar | Add the weather widget to the bar | wttr.in and Open-Meteo; without a city set, wttr.in places you by your IP address |
| AI usage in the bar | Added with an AI tool | That AI vendor's API, with your own login for that tool |

## Only when you start it

| You do | It contacts |
|---|---|
| Install, update or remove packages (`cuore update`, Install > ...) | Arch Linux's mirrors, the AUR for AUR packages, Cuore's package repository |
| Install a web app or terminal app | The site, for its icon |
| Install a theme from a git repository | That repository |
| Network speed test | fast.com (Netflix's speed test servers) |
| Install developer tools, AI tools, games | Each tool's own download source |
| Set up SSH with GitHub keys | github.com, for your public keys |
| Firmware updates (Update > Firmware) | The Linux Vendor Firmware Service |
| Tailscale, if you install it | Tailscale |

## Never

- Uploading logs: `cuore-save-log` and `cuore-debug` save them locally for you to share
  (D82).
- Pinging anything to see whether the network is up.
- Any server run by the project Cuore is based on.
