# Troubleshooting

### I broke my system with an update!

Go back to the system as it was before the update: see [System snapshots](47-system-snapshots.md). If that doesn't help, run `cuore-debug` to collect system information and include it in [an issue](https://github.com/CuoreLinux/cuore/issues). As a last resort, `cuore-reinstall` reinstalls Cuore's packages and resets its default settings; changes you made to those settings are lost.

### Why are some apps so large on my display?

Cuore assumes a 2x high-resolution display and sets `GDK_SCALE` to 2 in `~/.config/hypr/monitors.lua`. But if you're on a 1x display, you can change `local cuore_gdk_scale = 2` to 1 (and then restart any app that's oversized). See [the manual on monitors](33-monitors.md).

### Why isn't Caps Lock working?

In Cuore, Caps Lock is the compose key: it gives you [quick emojis](07-hotkeys.md#quick-emojis) and [other completions](07-hotkeys.md#quick-completions). Pressing both Shift keys together toggles Caps Lock. To move compose to another key, such as the right Alt key, edit `~/.config/hypr/input.lua`:

```
hl.config({
  input = {
    kb_options = "compose:ralt",
  },
})
```

### My Wi-Fi, Bluetooth, audio, or trackpad just stopped working

Before you restart the computer, restart just the part that stopped: _Update > Hardware_ in the Cuore menu has Wi-Fi, Bluetooth, Audio and Trackpad. This often fixes a Bluetooth headset that won't reconnect, a trackpad that stopped after sleep, or sound that went away when a monitor was unplugged.

### Why are my external speakers not playing?

They're probably not the selected output. Click the speaker icon on the right of the bar to open the volume popup, where you can pick the output device and set each app's volume.

### My laptop speakers sound off

On some laptops, Cuore automatically applies a speaker tuning that corrects the built-in speakers' frequency response. `cuore audio tuning status` tells you whether one is active on your machine, and `cuore audio tuning off` turns it off if you'd rather hear the speakers raw.

### Why can't I login or sudo with my password?

After too many wrong passwords, the account is locked for a while. To unlock it sooner, press `Ctrl + Alt + F2` to open a text console, log in as root, and run `faillock --reset --user [your-username]`.

### Why don't 1Password's approval prompts appear for its SSH agent or CLI?

There are two common causes:

- In 1Password, _Settings > Advanced > Use Hardware Acceleration_ must be on. The change takes effect after a restart.
- 1Password must have been opened at least once since the computer started.
