# Where every image and font comes from

Cuore ships no artwork without a licence and a credit (DECISIONS.md D73). This list is
the audit; a test (`test/shell.d/branding-test.sh`) checks the parts it can.

| Files | Source | Licence |
|---|---|---|
| `branding/*.svg`, `logo.svg`, `icon.png`, `icon.txt`, `logo.txt` | Drawn for Cuore | GPL-3.0 |
| Boot splash and login logos, every theme's `unlock.png`, `preview-unlock.png`, `preview.png` | Rendered from `branding/` and the theme by `tools/brand-assets` | GPL-3.0 |
| The drawn themes' `backgrounds/1-heart.jpg`, `2-dunes.jpg`, `3-beams.jpg`, `4-bloom.jpg` | Drawn from the theme's colours by `bin/cuore-theme-make <name> --style <design> --draw themes/<name>/colors.toml <out.jpg>` | GPL-3.0 |
| `default/chromium/extensions/yt-dlp/` icons | Drawn for Cuore | GPL-3.0 |
| Boot splash and login UI: field, lock, bullet, progress images | Upstream's own work | MIT (NOTICE) |
| `default/fonts/cuore/cuore.ttf` | U+E900 drawn for Cuore; the other marks are listed with their sources in `default/fonts/cuore/README.md` | see that README |
| Theme palettes | Listed in NOTICE | MIT, Apache-2.0, CC0-1.0 |
| T14s Gen 2a speaker EQ preset | "thinkpad-unsuck" by Sebastian Fleer, unchanged | MIT (NOTICE) |

Removed because they had no stated source or licence: upstream's wallpapers, the
manual's screenshots, theme previews, brand logos for web apps and AI vendors, and the
Lumon, Hackerman and Ristretto themes. Wallpapers from RiccardoPP/dotfiles
aren't shipped until their licence is clear.
