# Neovim

[Neovim](https://neovim.io/) is a modern implementation of [the vi editor](<https://en.wikipedia.org/wiki/Vi_(text_editor)>) created by Bill Joy all the way back in 1976. It's a modal editor: typing text and giving commands are separate modes. It takes a while to learn, and a few of its commands already go a long way.

If vim-style editing is new to you, `:Tutor` inside Neovim is a built-in lesson, and video courses such as [Vim As Your Editor](https://www.youtube.com/watch?v=X6AR2RMB5tE&list=PLm323Lc7iSW_wuxqmKx_xxNtJC_hJbQ7R) teach the basics.

Neovim can be configured in almost every way, from a few settings to a setup written from scratch.

Cuore installs Neovim as it comes, with no configuration of its own, when you choose it. If you'd like a ready-made setup, [LazyVim](https://www.lazyvim.org/) is a popular one; once it's installed, Cuore's themes colour it too.

## Starting Neovim

You can start Neovim using `Super + Shift + N` once it's your default editor (Setup > Defaults > Editor), but it's usually easier to drive it from the terminal by navigating to the directory you wish to work in and typing `n`. `n` is short for `nvim`, and opens the current folder. You can open a single file with `n myfile.txt`.

## Using Neovim for sudo edits

If you need to edit files that you can only change as a super user, you can use your default editor by running `sudoedit /etc/sudoers.d/00-sudo-only-file`.
