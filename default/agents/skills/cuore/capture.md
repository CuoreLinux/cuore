# Capture and Sharing

Read this before taking screenshots or screen recordings, extracting text from
the screen, or sharing files with other machines.

## Screenshots

```bash
cuore screenshot                            # Interactive smart-region flow
cuore capture screenshot region             # Select a region
cuore capture screenshot windows            # Pick a window
cuore capture screenshot fullscreen save    # Full screen, straight to disk (no editor)
```

The first argument picks the mode (`smart|region|windows|fullscreen`), the
second what happens with it (`slurp|copy|save`). `save` skips the annotation
editor and prints the saved path. Screenshots land in the configured Pictures
directory (override with `CUORE_SCREENSHOT_DIR`).

## Screen Recording

```bash
cuore screenrecord --fullscreen             # Start recording the full screen
# ...exercise whatever you want on film...
cuore screenrecord --stop-recording         # Stop; prints the saved path
```

Optional flags: `--with-desktop-audio`, `--with-microphone-audio`,
`--with-webcam` (plus `--webcam-device=` and `--webcam-size=`), and
`--resolution=<size>`. Without `--fullscreen` a region picker opens first.
Recordings land in the configured Videos directory (override with
`CUORE_SCREENRECORD_DIR`). Resize a live webcam overlay with
`cuore capture webcam resize <smaller|larger|reset|small|medium|large>`.

If recording fails to start, rerun with `CUORE_SCREENRECORD_DEBUG=true` to
collect a log at `$XDG_RUNTIME_DIR/cuore-screenrecord.log` (or `${XDG_STATE_HOME:-$HOME/.local/state}/cuore/cuore-screenrecord.log` without a session runtime directory) worth attaching to a bug
report.

## Text Capture (OCR)

```bash
cuore capture text    # Select a region; extracted text goes to the clipboard
```

## Sharing Files

```bash
cuore share clipboard               # Share the clipboard via LocalSend
cuore share file <path...>          # Share files with nearby devices
cuore share folder <path>           # Share a folder

cuore tailscale send <machine> <file...>    # Taildrop to a tailnet machine
cuore tailscale receive [directory]         # Save incoming Taildrop files
```

Shrink large captures before sharing them:

```bash
cuore transcode <input> [format] [resolution]   # Re-encode pictures/videos for sharing
```
