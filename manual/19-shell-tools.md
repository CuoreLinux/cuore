# Shell Tools

Besides the standard Linux tools, Cuore comes with fzf and ripgrep, and offers the others below in the chooser under _Terminal tools_.

## fzf

[fzf](https://junegunn.github.io/fzf/) gives you fuzzy finding of files via the `ff` alias. Go to any directory, type `ff`, and you'll be able to fuzzy find your way to any file in that tree, while seeing a preview of the files you're narrowing down on the right-hand side.

You can use `Ctrl + R` to use fzf to fuzzy find through your command history.

With LazyVim set up in Neovim, `Space Space` uses it too.

The full manual can be found via `man fzf`.

## Zoxide

[Zoxide](https://github.com/ajeetdsouza/zoxide) is a replacement for cd. It remembers the directories you've been in, so you can more easily jump to them next time. After `cd ~/.config/cuore` once, `cd cuore` (or even `cd cu`) takes you there.

The full manual can be found via `man zoxide`.

## ripgrep

[ripgrep](https://github.com/BurntSushi/ripgrep) searches the contents of files by using `rg <pattern> <path>`, like `rg Controller app/` to find all mentions of `Controller` in the directory app.

With LazyVim set up in Neovim, `Space S G` uses it too.

The full manual can be found via `man rg`.

## eza

[eza](https://eza.rocks/) is a replacement for ls. It gives you directory listings with more information, color, and icons. By default, eza has been aliased as ls. You can also use `lt` to get a listing of two-deep levels of nesting. `lsa` gives you a listing including hidden files. And `lta` a nested listing with hidden files.

The full manual can be found via `man eza`.

## fd

[fd](https://github.com/sharkdp/fd) is a simpler `find`. Use `fd person.rb` to find a file called `person.rb` within the current tree. `fd person.rb /` will search the entire file system. `fd person.rb / -H` searches the entire file system, including hidden directories.

The full manual can be found via `man fd`.

## bat

[bat](https://github.com/sharkdp/bat) is `cat` with syntax highlighting, line numbers, and paging. When installed, it also colours man pages and draws the previews in `ff`.

The full manual can be found via `man bat`.

## tldr

[tldr](https://tldr.sh/) shows short examples instead of a full manual: `tldr tar` gives the common ways to use `tar`.

## yt-dlp

[yt-dlp](https://github.com/yt-dlp/yt-dlp) downloads video from YouTube and hundreds of other sites. `yt-dlp <url>` grabs the best quality available into the current directory.

The full manual can be found via `man yt-dlp`.
