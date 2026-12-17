#!/bin/bash
# Literal $ text is written into fake commands on purpose.
# shellcheck disable=SC2016

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# The optional hardware fixes (D80): each installs only on matching hardware, and
# removing it takes back what it installed. Fakes record root and package actions.
tmp=$(mktemp -d)
trap 'kill $(jobs -p) 2>/dev/null || true; rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home" "$tmp/root"
log="$tmp/log"
printf '#!/bin/bash\necho "sudo $*" >>"%s"\n' "$log" >"$tmp/bin/sudo"
printf '#!/bin/bash\necho "systemctl $*" >>"%s"\n' "$log" >"$tmp/bin/systemctl"
printf '#!/bin/bash\necho "pkg-add $*" >>"%s"\n' "$log" >"$tmp/bin/cuore-pkg-add"
printf '#!/bin/bash\n[[ -e "%s/is-t14s" ]]\n' "$tmp" >"$tmp/bin/cuore-hw-thinkpad-t14s-gen2a"
printf '#!/bin/bash\n[[ -e "%s/has-kbd" ]]\n' "$tmp" >"$tmp/bin/cuore-hw-keyboard-backlight"
chmod +x "$tmp/bin/"*

cmd() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$ROOT/bin:$PATH" "$ROOT/bin/$1" >/dev/null 2>&1; }

# On other hardware, nothing installs.
: >"$log"
! cmd cuore-install-hardware-t14s-sleep || fail "the sleep fix refuses other hardware"
! cmd cuore-install-hardware-t14s-speaker-eq || fail "the speaker EQ refuses other hardware"
! cmd cuore-install-hardware-keyboard-light || fail "the keyboard light fix refuses a keyboard without a light"
[[ ! -s $log ]] || fail "nothing runs on other hardware" "$(cat "$log")"
pass "the hardware fixes refuse hardware they aren't for"

touch "$tmp/is-t14s" "$tmp/has-kbd"

cmd cuore-install-hardware-t14s-sleep || fail "the sleep fix installs on a T14s Gen 2a"
grep -q "sudo install -Dm644 $ROOT/default/hardware/thinkpad-t14s-gen2a/90-cuore-no-d3cold.rules /etc/udev/rules.d/90-cuore-no-d3cold.rules" "$log" ||
  fail "the sleep fix installs its udev rule" "$(cat "$log")"
cmd cuore-remove-hardware-t14s-sleep || fail "the sleep fix removes"
grep -q 'sudo rm -f /etc/udev/rules.d/90-cuore-no-d3cold.rules' "$log" || fail "removing the sleep fix deletes its rule"
pass "the sleep fix installs and removes its udev rule"

unit="$tmp/home/.config/systemd/user/cuore-keyboard-light-sync.service"
cmd cuore-install-hardware-keyboard-light || fail "the keyboard light fix installs"
[[ -f $unit ]] || fail "the keyboard light fix installs its user service"
grep -q 'systemctl --user enable --now cuore-keyboard-light-sync.service' "$log" || fail "the keyboard light service is enabled"
cmd cuore-remove-hardware-keyboard-light || fail "the keyboard light fix removes"
[[ ! -e $unit ]] || fail "removing the keyboard light fix deletes its service"
pass "the keyboard light fix installs and removes its user service"

preset="$tmp/home/.local/share/easyeffects/output/thinkpad-t14s-gen2a-speakers.json"
cmd cuore-install-hardware-t14s-speaker-eq || fail "the speaker EQ installs"
grep -q 'pkg-add easyeffects calf lsp-plugins-lv2' "$log" || fail "the speaker EQ installs EasyEffects and its plugins"
[[ -f $preset ]] || fail "the speaker EQ installs its preset"
grep -rq '"preset-name": "thinkpad-t14s-gen2a-speakers"' "$tmp/home/.local/share/easyeffects/autoload" ||
  fail "the speakers load the preset automatically"
cmd cuore-remove-hardware-t14s-speaker-eq || fail "the speaker EQ removes"
[[ ! -e $preset && ! -e $tmp/home/.config/systemd/user/cuore-speaker-eq.service ]] ||
  fail "removing the speaker EQ deletes its preset and service"
pass "the speaker EQ installs and removes its preset and service"

# EasyEffects needs the desktop: started with default.target it ran before the
# compositor and crashed until systemd gave up (D188).
eq="$ROOT/default/systemd/user/cuore-speaker-eq.service"
grep -qx 'WantedBy=graphical-session.target' "$eq" || fail "the speaker EQ starts with the desktop session"
grep -q '^After=graphical-session.target' "$eq" || fail "the speaker EQ waits for the desktop session"
grep -qx 'ConditionEnvironment=WAYLAND_DISPLAY' "$eq" || fail "the speaker EQ needs a display"
! grep -v '^#' "$eq" | grep -q 'default.target' || fail "the speaker EQ does not start before the desktop"

# The migration moves an installed copy over, once, and leaves others alone.
migration=$(grep -l "Start the speaker EQ with the desktop" "$ROOT"/migrations/*.sh)
units="$tmp/home/.config/systemd/user"
migrate_eq() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$PATH" bash -euo pipefail "$migration" >/dev/null; }
migrate_eq
[[ ! -e $units/cuore-speaker-eq.service ]] || fail "the migration does not install an EQ nobody chose"
mkdir -p "$units/default.target.wants"
printf '[Install]\nWantedBy=default.target\n' >"$units/cuore-speaker-eq.service"
ln -s "$units/cuore-speaker-eq.service" "$units/default.target.wants/cuore-speaker-eq.service"
migrate_eq
cmp -s "$units/cuore-speaker-eq.service" "$eq" || fail "the migration replaces the installed service"
[[ ! -e $units/default.target.wants/cuore-speaker-eq.service ]] || fail "the migration removes the early start"
[[ -L $units/graphical-session.target.wants/cuore-speaker-eq.service ]] || fail "the migration starts the EQ with the desktop"
rm -rf "$units/cuore-speaker-eq.service" "$units/graphical-session.target.wants"
pass "the speaker EQ starts with the desktop session"

# The wake fix and the keyboard light fix are faults fixed, not tastes: matching
# hardware gets them during installation, with nothing to tick (D194).
step() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$ROOT/bin:$PATH" bash -euo pipefail "$ROOT/install/$1"; }
light="$tmp/home/.config/systemd/user/cuore-keyboard-light-sync.service"
wanted="$tmp/home/.config/systemd/user/default.target.wants/cuore-keyboard-light-sync.service"
grep -qx 'run_logged "$CUORE_INSTALL/hardware/lenovo/thinkpad-t14s-gen2a-sleep.sh"' "$ROOT/install/hardware/all.sh" ||
  fail "installation runs the T14s wake step"
grep -qx 'run_logged "$CUORE_INSTALL/user/hardware/keyboard-light.sh"' "$ROOT/install/user/all.sh" ||
  fail "installation runs the keyboard light step"

rm -f "$tmp/is-t14s" "$tmp/has-kbd" "$light" "$wanted"
: >"$log"
step hardware/lenovo/thinkpad-t14s-gen2a-sleep.sh
step user/hardware/keyboard-light.sh
[[ ! -s $log && ! -e $light ]] || fail "other hardware gets neither fix" "$(cat "$log")"

touch "$tmp/is-t14s" "$tmp/has-kbd"
step hardware/lenovo/thinkpad-t14s-gen2a-sleep.sh
grep -q "sudo install -Dm644 $ROOT/default/hardware/thinkpad-t14s-gen2a/90-cuore-no-d3cold.rules /etc/udev/rules.d/90-cuore-no-d3cold.rules" "$log" ||
  fail "a T14s Gen 2a gets the wake fix during installation" "$(cat "$log")"
! grep -q 'udevadm' "$log" || fail "nothing is reloaded during installation, where no udev runs"
step user/hardware/keyboard-light.sh
cmp -s "$light" "$ROOT/default/systemd/user/cuore-keyboard-light-sync.service" || fail "a keyboard with its own light key gets the sync"
[[ -L $wanted ]] || fail "the sync starts with the first login"
! grep -q 'systemctl' "$log" || fail "the sync is linked in without a user manager"
pass "matching hardware gets the wake and keyboard light fixes during installation"

# A system installed before that gets them once, by migration.
apply=$(grep -l "Apply the wake and keyboard light fixes" "$ROOT"/migrations/*.sh)
printf '#!/bin/bash\necho "install t14s-sleep" >>"%s"\n' "$log" >"$tmp/bin/cuore-install-hardware-t14s-sleep"
chmod +x "$tmp/bin/cuore-install-hardware-t14s-sleep"
migrate_hw() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$ROOT/bin:$PATH" bash -euo pipefail "$apply" >/dev/null; }
rm -f "$light" "$wanted"
: >"$log"
migrate_hw
[[ -L $wanted ]] || fail "the migration links the keyboard light sync in"
cmp -s "$light" "$ROOT/default/systemd/user/cuore-keyboard-light-sync.service" || fail "the migration adds the keyboard light sync"
[[ -e /etc/udev/rules.d/90-cuore-no-d3cold.rules ]] || grep -qx 'install t14s-sleep' "$log" ||
  fail "the migration adds the wake fix" "$(cat "$log")"
rm -f "$tmp/is-t14s" "$tmp/has-kbd" "$light" "$wanted" "$tmp/bin/cuore-install-hardware-t14s-sleep"
: >"$log"
migrate_hw
[[ ! -e $light ]] || fail "the migration adds no keyboard light sync on other hardware"
! grep -q 't14s-sleep' "$log" || fail "the migration leaves other hardware alone"
touch "$tmp/is-t14s" "$tmp/has-kbd"
pass "an installed system gets the two fixes once, by migration"

# The sync keeps the saved level equal to the last level set with the keyboard key.
led="$tmp/leds/tpacpi::kbd_backlight"
mkdir -p "$led" "$tmp/run"
echo 1 >"$led/brightness"
echo 1 >"$led/brightness_hw_changed"
CUORE_LEDS="$tmp/leds" XDG_RUNTIME_DIR="$tmp/run" CUORE_KEYBOARD_LIGHT_INTERVAL=0.1 "$ROOT/bin/cuore-keyboard-light-sync" &
saved="$tmp/run/cuore-keyboard-light-level"
for _ in {1..20}; do
  [[ -f $saved ]] && break
  sleep 0.1
done
[[ $(<"$saved") == 1 ]] || fail "the sync starts from the current level"
echo 2 >"$led/brightness_hw_changed"
for _ in {1..20}; do
  [[ $(<"$saved") == 2 ]] && break
  sleep 0.1
done
[[ $(<"$saved") == 2 ]] || fail "a level set with the key is saved"
echo 0 >"$led/brightness"
sleep 0.3
[[ $(<"$saved") == 2 ]] || fail "a level set by software (the lock screen) isn't saved"
pass "the keyboard light sync saves only levels set with the key"

# Drivers only in the AUR (D109): offered after installation on matching hardware,
# never installed during it. These run on an isolated PATH of fakes plus a few
# basic tools, so nothing can fall through to a real package command.
aur="$tmp/aur"
mkdir -p "$aur"
printf '#!/bin/bash\necho "sudo $*" >>"%s"\n' "$log" >"$aur/sudo"
printf '#!/bin/bash\necho "aur-add $*" >>"%s"\n[[ ! -e "%s/aur-fails" ]]\n' "$log" "$tmp" >"$aur/cuore-pkg-aur-add"
printf '#!/bin/bash\necho "drop $*" >>"%s"\n' "$log" >"$aur/cuore-pkg-drop"
printf '#!/bin/bash\necho "pkg-add $*" >>"%s"\n' "$log" >"$aur/cuore-pkg-add"
printf '#!/bin/bash\necho "limine-update" >>"%s"\n' "$log" >"$aur/limine-update"
printf '#!/bin/bash\necho "01:00.0 VGA compatible controller: NVIDIA Corporation GP107"\n' >"$aur/lspci"
printf '#!/bin/bash\nexit 1\n' >"$aur/cuore-hw-nvidia-gsp"
for hw in nvidia-without-gsp framework16 tuxedo dell-xps-haptic-touchpad; do
  printf '#!/bin/bash\n[[ -e "%s/hw-%s" ]]\n' "$tmp" "$hw" >"$aur/cuore-hw-$hw"
done
chmod +x "$aur/"*
for tool in grep cat; do ln -s "$(command -v "$tool")" "$aur/$tool"; done
ln -s "$ROOT/bin/cuore-cmd-present" "$aur/cuore-cmd-present"

aur_cmd() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$aur" "$ROOT/bin/$1" >/dev/null 2>&1; }
fixes=(nvidia-legacy:nvidia-without-gsp framework16-keyboard:framework16 tuxedo-backlight:tuxedo)

: >"$log"
for fix in "${fixes[@]}"; do
  ! aur_cmd "cuore-install-hardware-${fix%%:*}" || fail "${fix%%:*} refuses other hardware"
done
[[ ! -s $log ]] || fail "no AUR driver installs on other hardware" "$(cat "$log")"
pass "the AUR drivers refuse hardware they aren't for"

for fix in "${fixes[@]}"; do touch "$tmp/hw-${fix##*:}"; done
for fix in "${fixes[@]}"; do
  aur_cmd "cuore-install-hardware-${fix%%:*}" || fail "${fix%%:*} installs on its hardware"
  aur_cmd "cuore-remove-hardware-${fix%%:*}" || fail "${fix%%:*} removes"
done
for line in \
  "aur-add nvidia-580xx-dkms nvidia-580xx-utils lib32-nvidia-580xx-utils" \
  "sudo tee /etc/mkinitcpio.conf.d/nvidia.conf" \
  "drop lib32-nvidia-580xx-utils nvidia-580xx-utils nvidia-580xx-dkms" \
  "sudo rm -f /etc/modprobe.d/nvidia.conf /etc/mkinitcpio.conf.d/nvidia.conf" \
  "aur-add qmk-hid" "drop qmk-hid" \
  "aur-add tuxedo-drivers-nocompatcheck-dkms" "sudo tee /etc/modprobe.d/blacklist-clevo-xsm-wmi.conf" \
  "drop tuxedo-drivers-nocompatcheck-dkms"; do
  grep -qxF "$line" "$log" || fail "the AUR drivers install and remove: $line" "$(cat "$log")"
done
[[ $(grep -c '^sudo limine-update$' "$log") == 2 ]] ||
  fail "the boot image is rebuilt after the NVIDIA driver comes and goes" "$(cat "$log")"
pass "the AUR drivers install from the AUR and remove what they installed"

: >"$log"
touch "$tmp/aur-fails"
! aur_cmd cuore-install-hardware-nvidia-legacy || fail "a failed NVIDIA driver install is reported"
grep -qxF "sudo rm -f /etc/modprobe.d/nvidia.conf /etc/mkinitcpio.conf.d/nvidia.conf" "$log" ||
  fail "a failed NVIDIA driver install takes its boot settings out again" "$(cat "$log")"
! grep -q '^sudo limine-update$' "$log" || fail "a failed NVIDIA driver install leaves the boot image alone"
rm "$tmp/aur-fails"
pass "a failed NVIDIA driver install leaves the boot settings as they were"

# During installation (offline), matching hardware gets a notice instead.
: >"$log"
for step in nvidia.sh framework16.sh fix-tuxedo-backlight.sh dell-xps-touchpad-haptics.sh; do
  touch "$tmp/hw-dell-xps-haptic-touchpad"
  out=$(PATH="$aur" "$BASH" "$ROOT/install/hardware/$step" 2>&1) || fail "$step runs during installation" "$out"
  [[ -n $out ]] || fail "$step tells the user what it skipped"
done
[[ ! -s $log ]] || fail "no AUR-only driver is installed during installation" "$(cat "$log")"
for package in nvidia-580xx-dkms qmk-hid tuxedo-drivers-nocompatcheck-dkms yt6801-dkms dell-xps-touchpad-haptics intel-ipu7-camera macbook12-spi-driver-dkms; do
  ! grep -qxF "$package" "$ROOT/install/cuore-other.packages" || fail "$package is not on the ISO"
done
pass "installation skips the AUR-only drivers with a notice and leaves them off the ISO"

# The YT6801 Ethernet adapter uses the kernel's own driver (dwmac-motorcomm)
# since Linux 7.2, so Cuore no longer offers the AUR one (D169).
! grep -rqs 'yt6801' "$ROOT/default/cuore/catalog.tsv" "$ROOT/default/cuore/cuore-menu.jsonc" "$ROOT/install/hardware" "$ROOT/bin" ||
  fail "the YT6801 adapter needs no driver from Cuore"
pass "the YT6801 adapter needs no driver from Cuore"
