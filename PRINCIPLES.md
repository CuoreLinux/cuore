# Principles

Cuore exists because your computer should be yours: running only what you
chose, talking to nobody you didn't ask it to.

These principles aren't goals to balance against convenience. They're the product.
A change that breaks one of them won't be merged, however useful it is.

## 1. You choose every piece

Cuore asks; it doesn't assume. Every extra starts unticked, and only what you
tick is downloaded. Your choices are written down in plain text
(`~/.config/cuore/choices`), so you can read them and change them, and
`cuore` adds or removes anything later.

## 2. Nothing is installed for someone else's benefit

Cuore never preinstalls, recommends, or orders anything because a company or
person wants it on your machine. Every extra is listed on equal terms, with a plain
description of what it is and who makes it.

## 3. Stay close to upstream

Cuore is based on an existing desktop (MIT; see NOTICE) and keeps its look and behaviour. We change only
what the principles need, and we bring upstream's fixes in through a documented
routine, so hardware support doesn't fall behind.

## 4. Local-first, no telemetry

The only network traffic is the packages you chose and the updates you start, from
the Arch Linux repositories and Cuore's own signed repository. No telemetry, no
update pings, and no servers run by anyone else.

## 5. Your files are yours

Cuore's defaults live in system files. Your settings live in your home folder, and
updates and migrations never overwrite them without asking. A snapshot is taken
before every update, so it can be undone.

## 6. Nothing happens without you

Nothing is installed or removed until you confirm the summary, and every step that
needs sudo says so first.

## 7. Open to everyone

Cuore is for everyone. It is usable from the keyboard alone, comes with a
high-contrast theme and larger text and cursor options, and its installer can be
translated. Discussions follow the Code of Conduct.

## 8. Free software

Cuore is licensed under the GPL-3.0. You can read it, change it, and share it,
and so can everyone you share it with.
