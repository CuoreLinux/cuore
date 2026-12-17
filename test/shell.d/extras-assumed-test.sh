#!/bin/bash
# Features that need a chooser extra check for it (D158). Screen recordings: mpv is a
# chooser extra, so the saved notice opens a recording with mpv, else the default
# app, else says where it is; the webcam overlay, an mpv window, says what to add
# instead of failing silently.
# shellcheck disable=SC2016 # the patterns are the script's own text, $ and all

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

script="$ROOT/bin/cuore-capture-screenrecording"
saved=$(sed -n '/mpv is a chooser extra, so without it the click/,/^    fi$/p' "$script")
grep -q 'cuore-cmd-present mpv' <<<"$saved" || fail "the saved notice checks for mpv"
grep -q -- '--exec xdg-open "$filename"' <<<"$saved" || fail "without mpv the notice opens the default app"
grep -q 'cuore-notification-send "Screen recording saved" "$filename"' <<<"$saved" || fail "with neither the notice names the file"
[[ $(grep -c -- '--exec mpv' "$script") -eq 1 ]] || fail "mpv is only run where it was checked for"
pass "a saved recording opens with mpv, else the default app, else names the file"

overlay=$(sed -n '/^start_webcam_overlay() {/,/^}/p' "$script")
grep -q 'cuore-cmd-missing mpv' <<<"$overlay" || fail "the webcam overlay checks for mpv"
grep -q 'The webcam overlay needs mpv' <<<"$overlay" || fail "the webcam overlay says it needs mpv"
pass "the webcam overlay says when it needs mpv"

# The Windows VM runs in Docker, which isn't in the base system (D158).
prereq=$(sed -n '/^check_prerequisites() {/,/^}/p' "$ROOT/bin/cuore-windows-vm")
grep -q 'cuore-cmd-missing docker' <<<"$prereq" || fail "the Windows VM checks for Docker"
grep -q 'cuore-choose --choose=docker --yes' <<<"$prereq" || fail "the Windows VM adds Docker through the chooser"
pass "the Windows VM adds Docker through the chooser when it's missing"
