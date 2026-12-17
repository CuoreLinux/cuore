# Text Extraction & Dictation

### Text Extraction

`Super + Ctrl + PrtScr` lets you select part of the screen; Tesseract, an open-source text recognizer, turns it into text on your computer and puts it on the clipboard, ready to paste with `Super + V`. It helps with text you can't select, like an address in a picture.

### Dictation

Cuore offers dictation with [Voxtype](https://voxtype.io/), which runs on your computer. Install it from _Install > AI > Dictation_ in the Cuore menu. It starts with a 150 MB English model; `voxtype setup model` picks another, and `~/.config/voxtype/config.toml` holds its settings.

Once installed, you dictate by holding down `F9` or by toggling with `Super + Ctrl + X`, and the dictated text will appear in the focused input area.
