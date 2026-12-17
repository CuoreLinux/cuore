# Other Packages

Beyond the chooser, Arch's official repositories and the Arch User Repository (AUR) have software of almost every kind.

_Install > Package_ in the Cuore menu (`Super + Space`) installs an Arch package: type to filter the list. In the terminal it's `cuore pkg add [package]`.

_Install > AUR_ does the same for the AUR. The AUR isn't checked by Arch: like npm or PyPI, anyone can upload to it, and its packages are built on your computer.

If you want to remove a package, you can use _Remove > Package_ from the Cuore menu. It removes the package, its config files, and dependencies nothing else needs. (You can also do it manually using `cuore pkg drop [package]`).
