# Installing next to another system

Cuore can go in free space on a disk, next to Windows or another system, instead of using the whole disk. The disk encryption choice is the same as on a full-disk install.

## Making space on Windows

1. In the Start menu, type `disk management` and open **Create and format hard disk partitions**.
2. Right-click the partition to make space on and choose **Shrink Volume**.
3. Enter how much to shrink it by. This becomes the space for Cuore, including its boot partition; the installer needs at least 32GB.

The freed space shows as _Unallocated_.

## Installing Cuore

Install as usual. After you pick the disk, choose **Free space install (alongside existing data)**: Cuore goes in the free space and keeps everything else on the disk.

## Adding other systems to the boot menu

After the install, the computer starts with Cuore's Limine boot menu. To add Windows or another system to it, run `limine-scan` and follow the prompts. The boot menu then lists them next to Cuore.

## Bitlocker

A free-space install doesn't work while BitLocker encrypts the whole drive. If the installer says BitLocker is on, start Windows, turn off **Settings > Privacy & security > Device encryption**, and wait for the drive to finish decrypting.
