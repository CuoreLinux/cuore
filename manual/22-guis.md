# GUIs

Cuore comes without graphical apps. Everything on this page is offered in the chooser during installation and under _Install > Choose Extras_ afterwards; once installed, each starts from the app launcher (`Super + Space`), and the ones with a hotkey get it.

## Files

Files (Nautilus) is a graphical file manager. `Super + Shift + F` opens it, and `Super + Shift + Alt + F` opens it in the folder your terminal is in. `Ctrl + L` lets you type a path, and `Space` on a file previews it.

USB sticks and SD cards are mounted when you plug them in and show up in the sidebar. For formatting a drive, checking its health or creating partitions, _Disks_ is in the chooser too.

Double-clicking a file opens it in the app you have for it: imv for pictures, mpv for video, Document Viewer for PDFs, and your editor for text, if you chose them.

## Obsidian

[Obsidian](https://obsidian.md/) is a note-taking app that keeps your notes as Markdown files. It's free to use, closed source, and its makers sell an optional [sync service](https://obsidian.md/sync) for phones and other computers.

`Super + Shift + O` starts it. To follow Cuore's theme, choose the `Cuore` theme in its settings.

## Pinta

[Pinta](https://www.pinta-project.com/) is a simple image editor for cropping, resizing, layers and other basic changes.

## LocalSend

[LocalSend](https://localsend.org/) sends files to other devices on the same network that run it, like AirDrop, between Linux, Windows, macOS, Android and iOS.

The Share menu, on `Super + Ctrl + S` or under _Trigger > Share_, has four entries:

- **Clipboard** sends what you've copied as a text file.
- **File** opens a file picker, for one or several files.
- **Folder** sends a whole folder.
- **Receive** opens LocalSend so another device can send to you.

From the terminal: `cuore share clipboard`, `cuore share file [path]` and `cuore share folder [path]`; without a path you get the picker. In Files, right-click a selection and choose _Send via LocalSend_.

Cuore's firewall is closed by default. Choosing LocalSend opens its port, and removing it closes the port again. See [security](48-security.md).

## LibreOffice

[LibreOffice](https://www.libreoffice.org/) is an office suite: word processor, spreadsheet, presentations, drawing and more. It opens and saves Microsoft Office files.

## Signal

[Signal](https://signal.org/) is an end-to-end encrypted messenger, made by a non-profit foundation. `Super + Shift + G` starts it.

## mpv

[mpv](https://mpv.io/) is a media player that plays nearly any video or audio file.

## OBS Studio

[OBS Studio](https://obsproject.com/) records or streams video from several sources at once: a screen, a webcam and a microphone, for example.

## Kdenlive

[Kdenlive](https://kdenlive.org/) is a video editor, for editing recordings before you share them. [Cutline](https://github.com/antoniowav/cutline), also in the chooser, trims and joins clips more simply.
