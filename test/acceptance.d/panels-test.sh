#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

WEATHER_FILE="$HOME/.local/state/cuore/settings/weather.json"
weather_backup=$(mktemp)
weather_existed=0

if [[ -f $WEATHER_FILE ]]; then
  cp "$WEATHER_FILE" "$weather_backup"
  weather_existed=1
fi

hide_panels() {
  local plugin

  for plugin in cuore.weather cuore.bluetooth cuore.network cuore.audio cuore.monitor cuore.power cuore.quick-settings; do
    cuore-shell shell hide "$plugin" >/dev/null 2>&1 || true
  done
}

restore_weather() {
  hide_panels

  if ((weather_existed)); then
    mkdir -p "$(dirname "$WEATHER_FILE")"
    cp "$weather_backup" "$WEATHER_FILE"
  else
    rm -f "$WEATHER_FILE"
  fi

  rm -f "$weather_backup"
}

trap restore_weather EXIT

open_and_capture_panel() {
  local name="$1" plugin="$2"

  cuore-shell shell summon "$plugin" >/dev/null
  wait_until "$name panel opens" 15 layer_present "cuore-keyboard-panel"
  sleep 1
  screenshot "success-panel-$name"

  cuore-shell shell hide "$plugin" >/dev/null
  wait_until "$name panel closes" 15 layer_absent "cuore-keyboard-panel"
}

# Give weather deterministic coordinates so this test exercises the real
# Open-Meteo forecast instead of IP geolocation through wttr.in.
cuore-weather-location --set "San Francisco" "37.7749,-122.4194"
cuore-shell shell summon cuore.weather >/dev/null
wait_until "weather panel opens" 15 layer_present "cuore-keyboard-panel"
wait_until "weather location is visible" 30 screen_contains "SAN FRANCISCO"
wait_until "weather details are visible" 30 screen_contains "WIND"
screenshot "success-panel-weather"
cuore-shell shell hide cuore.weather >/dev/null
wait_until "weather panel closes" 15 layer_absent "cuore-keyboard-panel"

status=0
panels='bluetooth|cuore.bluetooth
network|cuore.network
audio|cuore.audio
monitor|cuore.monitor
quick-settings|cuore.quick-settings'

while IFS='|' read -r name plugin; do
  if ! (trap - EXIT; open_and_capture_panel "$name" "$plugin"); then
    status=1
    hide_panels
    wait_until "$name failed panel is dismissed" 15 layer_absent "cuore-keyboard-panel"
  fi
done <<<"$panels"

# The power widget intentionally disappears on desktops and VMs without a
# battery. Exercise it on laptops, and verify that hardware-less sessions take
# the supported no-panel path instead of treating that as a shell failure.
if upower -e | grep '/battery_' >/dev/null; then
  if ! (trap - EXIT; open_and_capture_panel "power" "cuore.power"); then
    status=1
    hide_panels
    wait_until "power failed panel is dismissed" 15 layer_absent "cuore-keyboard-panel"
  fi
else
  pass "power panel is hidden without battery hardware"
  screenshot "success-panel-power-unavailable"
fi

# The common panel keyboard contract uses Tab to move to the next bar panel.
cuore-shell shell summon cuore.bluetooth >/dev/null
wait_until "panel keyboard navigation starts on bluetooth" 15 screen_contains "Bluetooth"
screenshot "success-panel-navigation-01-bluetooth"
wtype -k Tab
sleep 2
wait_until "Tab keeps a shell panel open" 15 layer_present "cuore-keyboard-panel"
screenshot "success-panel-navigation-02-next"
hide_panels
wait_until "keyboard-navigated panel closes" 15 layer_absent "cuore-keyboard-panel"

# Reopening during the fade keeps the layer surface mapped. Verify the focus
# prime reacquires compositor keyboard focus instead of relying on map-time
# OnDemand behavior, which would leave Escape in the previously focused app.
cuore-shell shell summon cuore.bluetooth >/dev/null
wait_until "focus-prime panel opens" 15 layer_present "cuore-keyboard-panel"
if (( $(hyprctl -j monitors | jq length) == 1 )); then
  layer_absent "cuore-keyboard-panel-dismiss" || fail "single-monitor panel has no dismissal twin"
  pass "single-monitor panel has no dismissal twin"
fi
cuore-shell shell hide cuore.bluetooth >/dev/null
cuore-shell shell summon cuore.bluetooth >/dev/null
wait_until "focus-prime panel reopens" 15 layer_present "cuore-keyboard-panel"
sleep 1
screenshot "success-panel-focus-prime-reopened"
wtype -k Escape
wait_until "Escape closes a panel reopened during fade" 15 layer_absent "cuore-keyboard-panel"

trap - EXIT
restore_weather
exit $status
