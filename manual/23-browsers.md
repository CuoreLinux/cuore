# Browsers

Cuore doesn't install a browser for you. The chooser offers Chromium (the open-source build), Chrome, Brave, Brave Origin, Firefox and [Zen](https://zen-browser.app/), on equal terms; they're also under _Install > Browser_ in the Cuore menu. Choosing one installs it, sets up its policies, and applies your theme where the browser allows it. `Super + Shift + Return` opens your default browser, and [web apps](25-web-apps.md) need a Chromium-based one.

## Making one the default

The first browser you choose becomes the default. To change it, go to _Setup > Defaults > Browser_, which lists the browsers you have and marks the current one.

From the terminal it's:

```bash
cuore default browser firefox
```

Run it with no argument and it tells you the current default. Every app that opens a link uses the browser you pick, not only Cuore's hotkeys.

## Copy URL and Download Video

The Chromium-family browsers (Chromium itself, Chrome, and Brave) come with two Cuore extensions that reach out of the browser and into the rest of your system.

**Copy URL** puts the current tab's address on your clipboard with `Alt + Shift + L`. It goes through the system clipboard, so a notice confirms it and the address is in [clipboard history](08-unified-clipboard-history.md) right away. There's a toolbar button too, if you prefer clicking.

**Download Video** grabs the video playing on the page you're looking at with `Alt + Shift + D`. It hands the address to [yt-dlp](https://github.com/yt-dlp/yt-dlp) (a chooser extra, needed for this), which works on many sites, and the file goes to `~/Videos`. Progress shows up in the same on-screen display that volume and brightness use, updating in place rather than stacking up notifications. Set `CUORE_YTDLP_DIR` if you'd rather the files went somewhere else — see the [FAQ](46-faq.md) for where to put environment variables.

Both extensions talk to Cuore through a small native messaging host, which gets installed for you along with the browser. That's the piece that lets a web page's video end up in your home directory and a URL end up in your clipboard manager, which a normal extension can't do on its own.

These are Chromium-family only. Firefox and Zen don't get them.

## Firefox and Zen

Firefox and Zen get a policies file with Cuore's defaults and run natively on Wayland, for sharp scaling and smooth touchpad scrolling.

They don't get the Chromium extensions above, and Cuore doesn't theme them.

## Removing one again

Any browser can be removed again under _Remove > Browser_ or in the chooser.
