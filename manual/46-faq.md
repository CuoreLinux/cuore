# FAQ

### How do I switch between keyboard layouts?

Edit your `~/.config/hypr/input.lua` file and add this to switch between layouts on `Left Alt + Right Alt`:

```
hl.config({
  input = {
    -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt
    kb_layout = "us,fr",
    kb_options = "compose:caps,shift:both_capslock_cancel,grp:alts_toggle",
  },
})
```

The bar will automatically show your current keyboard layout once you have multiple layouts configured (and you can click it to switch too).

### How do I change the clock format to 12-hour?

Right-click the clock in the bar to cycle through the common formats, including the 12-hour ones. You can also set the format directly:

```
cuore bar set cuore.clock format "dddd h:mm AP"
```

This will display Sunday 10:55 AM.

### How do I change my timezone?

Run _Update > Timezone_ in the Cuore menu and pick from the list. If the timezone is right but the clock itself has drifted, _Update > Time_ restarts the time synchronization for you.

### How do I change how dates, numbers and paper sizes look?

The installer asks for your region on its _Language and region_ screen, and you can change it any time with _Setup > Language and Region_ in the Cuore menu. Pick your region from the list (type to search) and enter your password when asked. Dates, times, numbers, currency, paper size and units then follow that region from your next login. Cuore itself stays in English for now, so apps keep their English text too.

Behind the scenes this sets the format lines (`LC_TIME`, `LC_NUMERIC`, `LC_PAPER` and the rest) in `/etc/locale.conf` and leaves `LANG` alone.

### How do I change my DNS, share my Wi-Fi, or check my connection speed?

Those all live in [networking](35-networking.md).

### How do I check how fast my disk is?

_Trigger > Speed Test > Disk Speed Test_ measures live read and write speed on your drive, or `cuore disk speedtest` from the terminal.

### How do I add a printer?

Printing is set up and running out of the box, and you add each printer yourself from _Print Settings_ in the app launcher (`Super + Space`).

Choose _Add_, and give it a moment to look: a printer plugged in over USB, and most network printers, are found for you. If yours isn't in the list, pick _Network Printer > Internet Printing Protocol (ipp)_ and enter its address — the printer's own display or its web page will tell you what that is, usually something like `192.168.1.50` with a queue of `ipp/print`. _Forward_ then offers a driver, where a modern printer works best on the driverless _IPP Everywhere_ profile and an older one wants the model's own driver.

Right-click a printer and choose _Set as Default_ to pick which one your apps reach for first, and _Properties_ to set paper size, duplex and quality.

Printers on the network aren't added on their own; add each one as above. Printing to a PDF file works without any printer.

### How do I change where screenshots or screenrecordings are saved?

If you want screenshots to be saved to `~/Pictures/Screenshots` instead of just `~/Pictures`, you can add this to a file under `~/.config/uwsm/env.d/` (like `~/.config/uwsm/env.d/capture`):

```
export CUORE_SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
```

You can do the same for screenrecordings using `CUORE_SCREENRECORD_DIR`.

Create the folder first, then log out and back in for the change to take effect.

### Can I change the brightness of an Apple Studio Display or Pro Display XDR?

Yes: the keyboard's brightness keys work on them.

### How do I add or remove apps?

Cuore installs only the apps you pick. _Install > Choose Extras_ in the Cuore menu opens the same list the installer showed: tick an app with `x` to add it, untick it to remove it, and press Enter to apply.

_Remove > Package_ lists every installed package: select packages with Tab and press Enter to remove them. _Remove > Web App_ removes web apps.

---

For errors and broken bits, see [the Troubleshooting section](45-troubleshooting.md).
