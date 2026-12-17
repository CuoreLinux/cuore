# Branding

You can put your own logo or image on the boot unlock screen, the screensaver and the About screen.

### Boot unlock

You can use `cuore plymouth preview` to see what your custom logo and colors would look like. It takes a background color, a text color, a logo png, and a path for the preview image:

```
cuore plymouth preview '#1d2021' '#ebdbb2' logo.png preview.png
```

Then apply the setup with `cuore plymouth set '#1d2021' '#ebdbb2' logo.png`, which will also give the SDDM login screen the same colors and logo. If you want to revert, you can use `cuore plymouth reset`.

### Screensaver

You can change the logo used for the screensaver under _Style > Screensaver_. It draws text, so you can write it yourself, or give it a PNG or SVG image to turn into text art.

There are three entries in that menu:

- **Edit Text** opens `~/.config/cuore/branding/screensaver.txt` in your editor. Type or paste whatever you like, like text art or your name. When you save and close it, the screensaver starts so you can see it.
- **Set From Image** opens a file picker for a png or svg, converts it to ASCII, and shows you the result. Logos with a clear silhouette work far better than photos.
- **Restore Default** puts the Cuore logo back.

### About screen

The same three options are under _Style > About_ for the _About_ screen you get from the Cuore menu, and they work identically — the file is `~/.config/cuore/branding/about.txt`, and the About window pops up after each change. The About art is converted to a smaller size than the screensaver's, since it has to fit in a window rather than fill your display.

### Converting images yourself

Both _Set From Image_ entries use `cuore transcode ascii`, which you can run directly if you want control over the conversion:

```
cuore transcode ascii ~/logo.svg ~/.config/cuore/branding/screensaver.txt --width 100
```

It takes `--width` and `--height` in terminal columns and rows, a `--mode` of either `braille` (the default, and much finer) or `block`, a `--threshold` percentage for deciding which pixels count as part of the logo, and `--invert` for when your logo is light on a dark background. If a conversion comes out as a blob, the threshold is usually the knob to turn.
