#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# Apps are choices (D75): the firewall opens nothing for an app that isn't installed.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
for tool in bash cat chmod mktemp rm sed; do ln -s "$(command -v "$tool")" "$tmp/bin/$tool"; done
printf '#!/bin/bash\nprintf "ufw %%s\\n" "$*" >>"%s/log"\n' "$tmp" >"$tmp/bin/ufw"
printf '#!/bin/bash\nprintf "systemctl %%s\\n" "$*" >>"%s/log"\n' "$tmp" >"$tmp/bin/systemctl"
chmod +x "$tmp/bin/ufw" "$tmp/bin/systemctl"

run_firewall() {
  : >"$tmp/log"
  PATH="$tmp/bin" bash -eE -c 'source "$1"' bash "$ROOT/install/config/firewall.sh" 2>/dev/null || true
}

run_firewall
! grep -q '^ufw allow 53317' "$tmp/log" || fail "no LocalSend port opens without LocalSend"
! grep -q 'allow-docker-dns' "$tmp/log" || fail "no Docker rule without Docker"
grep -q '^ufw delete allow 53317/tcp$' "$tmp/log" || fail "a removed LocalSend's port is closed (D96)"
grep -q '^ufw delete allow in proto udp from 172.16.0.0/12 to 172.17.0.1 port 53$' "$tmp/log" ||
  fail "a removed Docker's DNS rule is deleted (D96)"
grep -q '^ufw default deny incoming$' "$tmp/log" || fail "the firewall still denies incoming"
pass "the firewall opens nothing for apps that aren't installed"

printf '#!/bin/bash\n' >"$tmp/bin/localsend"
printf '#!/bin/bash\n' >"$tmp/bin/docker"
chmod +x "$tmp/bin/localsend" "$tmp/bin/docker"
run_firewall
grep -q '^ufw allow 53317/tcp$' "$tmp/log" || fail "LocalSend's port opens when it's installed"
grep -q 'allow-docker-dns' "$tmp/log" || fail "Docker's DNS rule is added when it's installed"
pass "installed apps still get their firewall rules"

# ufw-docker installs its protections with Docker and takes them out without it.
printf '#!/bin/bash\nPATH=/bin\nprintf "ufw-docker %%s\\n" "$*" >>"%s/log"\n' "$tmp" >"$tmp/bin/ufw-docker"
chmod +x "$tmp/bin/ufw-docker"
run_firewall
grep -q '^ufw-docker install$' "$tmp/log" || fail "ufw-docker's protections are installed with Docker" "$(cat "$tmp/log")"
rm "$tmp/bin/docker"
run_firewall
grep -q '^ufw-docker uninstall$' "$tmp/log" || fail "ufw-docker's protections are taken out without Docker" "$(cat "$tmp/log")"
pass "the firewall follows LocalSend and Docker both ways (D96)"

# The chooser refreshes the firewall when it adds or removes either.
for line in "cuore-pkg-aur-add localsend-bin && cuore-firewall-refresh" "cuore-pkg-drop localsend-bin && cuore-firewall-refresh"; do
  grep -qF "$line" "$ROOT/default/cuore/catalog.tsv" || fail "the chooser refreshes the firewall for LocalSend"
done
grep -q '^cuore-firewall-refresh$' "$ROOT/bin/cuore-install-docker" "$ROOT/bin/cuore-remove-docker" ||
  fail "the Docker commands refresh the firewall"
[[ $(grep -n 'cuore-firewall-refresh\|cuore-pkg-drop ufw-docker' "$ROOT/bin/cuore-remove-docker" | head -1) == *cuore-firewall-refresh* ]] ||
  fail "removing Docker lets ufw-docker take its rules out before it goes"
pass "the chooser refreshes the firewall when LocalSend or Docker comes or goes"
