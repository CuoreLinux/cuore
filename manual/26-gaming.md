# Gaming

Cuore isn't just for work. The chooser (`cuore choose`, and the installer's extras screen) offers Sprawl, a keyboard-first pixel-art city builder. Steam and RetroArch for native and retro play are under _Install > Gaming_ in the Cuore menu, and Moonlight for streaming games from a PC is with the apps. None of them is installed until you choose it.

## Sprawl

[Sprawl](https://github.com/antoniowav/sprawl) is a small city builder you play from the keyboard. It follows your Cuore theme, and keeps its saves in `~/.local/share/sprawl`. Tick it under _Games_ in `cuore choose`, then start it with `Super + Space`.

With Valve's [Proton compatibility layer](https://en.wikipedia.org/wiki/Proton_(software)), tens of thousands of Windows games run on Linux. The [Steam Deck](https://store.steampowered.com/steamdeck/) runs an Arch-based system too.

All gaming installers live under _Install > Gaming_ in the Cuore menu (`Super + Space`). If you ever want to undo one, use _Remove > Gaming_.

## Steam

Install [Steam](https://store.steampowered.com/) by selecting _Install > Gaming > Steam_ from the Cuore menu (`Super + Space`).

After you've installed it, you'll be able to launch Steam with `Super + Space`.

Note that Steam can take 10-20 seconds to start up, and it's not going to provide any visual feedback that it's loading.

## RetroArch

Install [RetroArch](https://www.retroarch.com/) by selecting _Install > Gaming > RetroArch_ from the Cuore menu (`Super + Space`). It comes with the full set of libretro cores, for the classic consoles and computers, and Cuore sets it up with the CRT Royale shader, which imitates an old CRT screen.

To get going:

1. Drop your BIOS files into `~/Games/bios` and your ROMs into `~/Games/roms`.
2. Launch RetroArch with `Super + Space` and typing `retro`.
3. Scan the `~/Games/roms` folder, and your games are listed.

You can also give a favorite game its own entry in the app launcher with _Install > Gaming > RetroArch Game Launcher_, which lets you pick a core and a ROM, and jump straight into the game from `Super + Space`.

## Moonlight (Game streaming from a PC)

Once you've chosen the [Moonlight client](https://github.com/moonlight-stream/moonlight-qt), you can stream games from a PC running [Sunshine](https://app.lizardbyte.dev/Sunshine/). Launch Moonlight via `Super + Space`.

With both computers on a cable, streaming feels close to playing locally, at your screen's resolution, 120 Hz and a high bitrate. It also lets you play games that don't run on Linux.

You can also make a Cuore computer the host by running `cuore install service sunshine`, which installs Sunshine and opens the Moonlight streaming ports for your LAN and Tailscale.
