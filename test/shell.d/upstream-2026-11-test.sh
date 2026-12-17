#!/bin/bash
# Upstream fixes adapted by hand in the November 2026 review (D183): Cuore's own
# keyring is refreshed before an update, hibernation names an unencrypted disk by
# its filesystem UUID, and Intel GPUs that lspci names only "[Intel Graphics]"
# get hardware video decoding.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
calls="$tmp/calls"

# Only fakes and the few basic tools the scripts need: a missing fake must never
# reach this computer's real pacman or sudo (CLAUDE.md).
for tool in bash tr grep sed cat env; do
  ln -s "$(command -v "$tool")" "$tmp/bin/$tool"
done
fake() { # name body
  printf '#!/bin/bash\n%s\n' "$2" >"$tmp/bin/$1"
  chmod +x "$tmp/bin/$1"
}
fake sudo 'exec "$@"'
fake pacman "echo \"pacman \$*\" >>\"$calls\""
fake pacman-key "echo \"pacman-key \$*\" >>\"$calls\""
fake cuore-pkg-missing 'exit 1'
fake cuore-pkg-add "echo \"cuore-pkg-add \$*\" >>\"$calls\""

: >"$calls"
PATH="$tmp/bin" CUORE_PATH="$ROOT" "$ROOT/bin/cuore-update-keyring" >/dev/null
grep -qx 'pacman -Sy --noconfirm archlinux-keyring' "$calls" || fail "Arch's keyring is refreshed" "$(cat "$calls")"
grep -qx 'pacman -S --needed --noconfirm cuore-keyring' "$calls" || fail "Cuore's keyring is refreshed" "$(cat "$calls")"
[[ $(grep -n 'archlinux-keyring' "$calls" | cut -d: -f1) -lt $(grep -n -- '--needed --noconfirm cuore-keyring' "$calls" | cut -d: -f1) ]] ||
  fail "Cuore's keyring comes after the package lists are fresh" "$(cat "$calls")"
pass "an update refreshes Arch's keyring and Cuore's own"

# The function alone, with a fake findmnt: running the whole of hibernation
# setup needs a swapfile and root.
resume_device=$(sed -n '/^resume_device() {$/,/^}$/p' "$ROOT/bin/cuore-hibernation-setup")
[[ -n $resume_device ]] || fail "hibernation setup has resume_device"
resume() { # source uuid
  fake findmnt "case \"\$*\" in *UUID*) echo '$2' ;; *) echo '$1' ;; esac"
  PATH="$tmp/bin" bash -c "$resume_device; SWAP_FILE=/swap/swapfile; resume_device"
}
[[ $(resume /dev/nvme1n1p2 1234-abcd) == UUID=1234-abcd ]] || fail "an unencrypted disk is named by UUID" "$(resume /dev/nvme1n1p2 1234-abcd)"
[[ $(resume '/dev/nvme1n1p2[/@swap]' 1234-abcd) == UUID=1234-abcd ]] || fail "a subvolume suffix doesn't matter"
[[ $(resume /dev/mapper/root 1234-abcd) == /dev/mapper/root ]] || fail "an encrypted install keeps its device-mapper name"
[[ $(resume /dev/nvme0n1p2 "") == /dev/nvme0n1p2 ]] || fail "without a UUID the kernel name is kept"
# shellcheck disable=SC2016 # the script's own text
grep -qF 'RESUME_DEVICE=$(resume_device)' "$ROOT/bin/cuore-hibernation-setup" || fail "the resume parameter uses resume_device"
pass "hibernation names an unencrypted disk by its filesystem UUID"

video() { # lspci line
  fake lspci "echo '$1'"
  : >"$calls"
  PATH="$tmp/bin" bash "$ROOT/install/hardware/intel/video-acceleration.sh"
  cat "$calls"
}
[[ $(video '00:02.0 VGA compatible controller: Intel Corporation Wildcat Lake [Intel Graphics] (rev 02)') == "cuore-pkg-add intel-media-driver libvpl vpl-gpu-rt" ]] ||
  fail 'a GPU named only "[Intel Graphics]" gets the media driver'
[[ $(video '00:02.0 VGA compatible controller: Intel Corporation Mobile GMA 4500') == "cuore-pkg-add libva-intel-driver" ]] ||
  fail "an old GMA GPU keeps its own driver"
[[ -z $(video '00:02.0 VGA compatible controller: Advanced Micro Devices Radeon') ]] || fail "another vendor's GPU installs nothing"
pass "Intel GPUs named only \"[Intel Graphics]\" get hardware video decoding"

# PipeWire asks RealtimeKit for realtime priority, and Arch's pipewire doesn't
# depend on it: without it sound crackles under load. Clients ask rtkit itself
# rather than through the desktop portal, whose zero budget gets them killed.
grep -qxF rtkit "$ROOT/install/cuore-base.packages" || fail "rtkit comes with the base"
for conf in client jack; do
  grep -qx '  rtportal.enabled = false' "$ROOT/etc/pipewire/$conf.conf.d/50-cuore-rtkit.conf" ||
    fail "PipeWire's $conf settings ask rtkit directly"
done
pass "PipeWire gets realtime priority from rtkit"

# cuore update -y asks nothing (upstream's unattended restart step): after a
# kernel update it says a restart is needed instead of waiting on a prompt,
# which held the update test for an hour.
# No installed kernel is the running one: pacman owns none of them here.
fake pacman 'exit 1'
fake uname 'echo 0.0.0-running'
fake pgrep 'exit 1'
fake readlink 'exit 1'
fake gum "echo \"gum \$*\" >>\"$calls\"; exit 1"
fake cuore-system-reboot "echo reboot >>\"$calls\""
fake cuore-restart-shell 'exit 0'
for tool in basename dirname; do ln -s "$(command -v "$tool")" "$tmp/bin/$tool"; done
: >"$calls"
out=$(HOME="$tmp" PATH="$tmp/bin" CUORE_UPDATE_UNATTENDED=1 "$ROOT/bin/cuore-update-restart" </dev/null)
[[ ! -s $calls ]] || fail "an unattended update asks nothing and restarts nothing" "$(cat "$calls")"
grep -qx 'Linux kernel has been updated. Restart the computer when you are ready.' <<<"$out" ||
  fail "an unattended update says a restart is needed" "$out"
: >"$calls"
HOME="$tmp" PATH="$tmp/bin" "$ROOT/bin/cuore-update-restart" </dev/null >/dev/null
[[ ! -s $calls ]] || fail "without a terminal nothing is asked" "$(cat "$calls")"
pass "an unattended update says a restart is needed instead of asking"
