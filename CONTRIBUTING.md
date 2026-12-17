# Contributing to Cuore

Thank you for wanting to help. Everyone is welcome here, whatever your experience:
reporting a bug, fixing a typo or translating a screen counts as much as writing code.
Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you start

Read [PRINCIPLES.md](PRINCIPLES.md). They are what Cuore is, so a change that breaks
one isn't merged, however useful it is. In short: nothing is preinstalled, nothing
talks to the network unless you asked, your files are yours, and everything works
from the keyboard.

## Ways to help

- **Report a bug:** open an issue with the bug form. Say what you did, what you
  expected and what happened. `cuore-debug` saves a log on your computer that you can
  attach; nothing is uploaded for you.
- **Ask a question or suggest an idea:** start a discussion.
- **Suggest an app for the chooser:** start a discussion with the app's name, what it
  does, who makes it, its licence and where its package comes from (Arch's
  repositories, the AUR, or elsewhere). Apps are listed on equal terms with a neutral
  description; nothing is recommended or ticked for you.
- **Translate:** the installer and the chooser can be translated (`po/`).
- **Fix or improve something:** open a pull request, as below.

## Making a change

1. Fork the repository and make a branch.
2. Make one change per pull request, with tests. Our tests are listed in `tests/all`;
   tests in upstream's style go in `test/shell.d/`. Tests never run an installer,
   `pacman` or `snapper` for real: they use fake commands in throwaway folders (see
   [docs/testing.md](docs/testing.md)).
3. Run the checks. They need nothing installed beyond `make`, `git`, `curl` and, for
   `make test`, rootless `podman`:

   ```sh
   make lint       # ShellCheck and shfmt
   make test       # our tests and upstream's suite, in an Arch container
   make security   # secret scan
   ```

4. If your change decides something (a new package, a new source, a change in
   behaviour), add an entry at the end of [DECISIONS.md](DECISIONS.md) saying what
   was decided and why. Old entries are never edited.
5. Open the pull request and fill in the template.

Scripts are Bash with `set -euo pipefail`, indented with two spaces, and pass
ShellCheck and shfmt. Commit messages have a short subject in the imperative ("Fix
the clock in the bar") and a body that says why.

## Changes we can't take

- Anything that preinstalls an app, recommends one over another, or adds telemetry,
  update checks or any other network call the user didn't start.
- A dependency on servers run by anyone other than Arch Linux or Cuore.
- `-git` packages, or a new package source without a DECISIONS.md entry.
- Artwork, fonts or code without a licence that allows it, or without credit.

## Fixes from upstream

Cuore is based on another MIT-licensed project (see [NOTICE](NOTICE)). Fixes from it come in through
`tools/upstream-pick`, one commit each, as [docs/upstream.md](docs/upstream.md)
describes.

## Security issues

Please don't open an issue for a security problem. See [SECURITY.md](SECURITY.md).
