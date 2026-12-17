# System sleep

Suspend is available from the start. Hibernation needs setting up first, because it needs disk space.

### Power profiles

On a laptop, Cuore remembers your power profile separately for plugged in and running on battery, and switches between the two as you plug and unplug. Out of the box that means performance on AC and balanced on battery.

You can see what your machine offers with `cuore powerprofiles list`, and set the one you want for the state you're currently in with `cuore powerprofiles set autodetect power-saver`. To set the other state without unplugging anything, name it directly: `cuore powerprofiles set battery power-saver`. Whatever you pick is what you'll get back the next time you're in that state.

### Suspend

Suspend is under _System_ (`Super + Esc`). If it doesn't work well on your computer, run `cuore toggle suspend` to hide it; run it again to bring it back.

### Hibernation

Run `cuore hibernation setup` in a terminal. It creates a `/swap` subvolume on the system drive as large as your memory, so a computer with 32GB of memory needs at least 32GB free.

Hibernate then shows under _System_ (`Super + Esc`). If it doesn't work well on your computer, `cuore hibernation remove` removes it and frees the space.
