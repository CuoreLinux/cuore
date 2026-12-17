# Development Tools

## Alternative Editors

Cuore doesn't install an editor for you: you choose one during installation, and the one you pick becomes the default. You can add more any time from the Cuore Menu (`Super + Space`) under _Install > Editor_, where you'll find Zed, Cursor, Sublime Text, Helix, Neovim, Vim, and Emacs. If yours isn't there, look under _Install > Package_ for an Arch package, or _Install > AUR_ for the AUR.

Theme matching is offered for `Cursor`, `VSCodium`, and `Helix`.

You can set the system-wide default editor under `Setup > Defaults > Editor`.

## Environment

_Install > Development_ in the Cuore menu (`Super + Space`) sets up development environments: Node.js, Bun and Deno for JavaScript, PHP with Laravel and Symfony, Go, Rust, Python, Java, Elixir with Phoenix, .NET, OCaml, Zig, Clojure and Scala.

Most of these are managed by [mise](https://mise.jdx.dev/), which installs several versions of a language side by side, like virtualenv for Python or nvm for Node.js, for many languages. mise is added with the first of them.

`mise use -g python` installs Python and makes it the default; in a project with a `.python-version` file, `mise i` installs what it names.

## Docker

[Docker](https://www.docker.com/) runs isolated containers. It's a chooser extra; choosing it installs Docker and [Docker Compose](https://docs.docker.com/compose/) and sets them up.

By default your user is *not* in the `docker` group. That group is effectively passwordless root — anything in it can `docker run -v /:/host` and take over the machine — so a single rogue script or dependency running as you would otherwise be one command away from root. So on the command line you run Docker with `sudo` (`sudo docker ps`, `sudo docker compose up`), and the graphical tools that talk to the daemon — the Docker TUI on `Super + Shift + D` and the Windows VM — ask for authorization when they need it. If you want the convenience of a groupless setup back and understand the tradeoff, enable it from **Setup > Security > Sudoless Docker** (or run `cuore-setup-security-sudoless-docker`), which adds you to the `docker` group after a warning; then plain `docker` and the `d` alias work without `sudo` again.

LazyDocker, a terminal app for managing containers (also in the chooser), opens with `Super + Shift + D`; it asks for authorization the first time unless sudoless Docker is on.

You can setup the common databases for local development in Docker using _Install > Development > Docker DB_ in the Cuore menu.

## GitHub CLI

[The GitHub CLI](https://cli.github.com/), a chooser extra, signs in to your GitHub account and clones private repositories. Choosing it adds a small launcher, and `gh` downloads itself the first time you run it. To authenticate, run `gh auth login`. Then you can checkout private repositories using `gh repo clone org/repo`.

`gh` on its own lists everything else it does.

`ghui`, a terminal app for pull requests, comes the same way, and [lazygit](https://github.com/jesseduffield/lazygit), a terminal app for git, is in the chooser too.
